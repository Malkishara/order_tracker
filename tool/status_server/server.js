const http = require('node:http');
const path = require('node:path');

const validStatuses = new Set([
  'draft',
  'confirmed',
  'cancelled',
  'delivered',
  'partiallyDelivered',
  'rescheduled',
  'failedToDeliver',
]);
const maxBodyBytes = 64 * 1024;

function sendJson(response, statusCode, body) {
  response.writeHead(statusCode, {
    'content-type': 'application/json; charset=utf-8',
  });
  response.end(JSON.stringify(body));
}

async function readJsonBody(request) {
  const chunks = [];
  let totalBytes = 0;
  for await (const chunk of request) {
    totalBytes += chunk.length;
    if (totalBytes > maxBodyBytes) {
      const error = new Error('Request body is too large.');
      error.statusCode = 413;
      throw error;
    }
    chunks.push(chunk);
  }

  if (totalBytes === 0) return {};

  let body;
  try {
    body = JSON.parse(Buffer.concat(chunks).toString('utf8'));
  } catch {
    const error = new Error('Request body must be valid JSON.');
    error.statusCode = 400;
    throw error;
  }

  if (body === null || typeof body !== 'object' || Array.isArray(body)) {
    const error = new Error('Request body must be a JSON object.');
    error.statusCode = 400;
    throw error;
  }
  return body;
}

function createStatusServer({ db, messaging, serverTimestamp }) {
  if (!db || !messaging || typeof serverTimestamp !== 'function') {
    throw new TypeError('Firestore, messaging, and serverTimestamp are required.');
  }

  return http.createServer(async (request, response) => {
    let pathname;
    try {
      pathname = new URL(request.url || '/', 'http://localhost').pathname;
    } catch {
      sendJson(response, 400, { error: 'Invalid request path.' });
      return;
    }

    const route = /^\/orders\/([^/]+)\/status$/.exec(pathname);
    if (!route) {
      sendJson(response, 404, { error: 'Route not found.' });
      return;
    }
    if (request.method !== 'POST') {
      response.setHeader('allow', 'POST');
      sendJson(response, 405, { error: 'Method not allowed.' });
      return;
    }

    let orderId;
    try {
      orderId = decodeURIComponent(route[1]);
    } catch {
      sendJson(response, 400, { error: 'Invalid order id.' });
      return;
    }
    if (!orderId || orderId.includes('/')) {
      sendJson(response, 400, { error: 'Invalid order id.' });
      return;
    }

    let body;
    try {
      body = await readJsonBody(request);
    } catch (error) {
      sendJson(response, error.statusCode || 400, { error: error.message });
      return;
    }
    if (typeof body.status !== 'string' || !validStatuses.has(body.status)) {
      sendJson(response, 400, {
        error: `Status must be one of: ${[...validStatuses].join(', ')}.`,
      });
      return;
    }

    const status = body.status;
    const orderRef = db.collection('orders').doc(orderId);
    try {
      const orderSnapshot = await orderRef.get();
      if (!orderSnapshot.exists) {
        sendJson(response, 404, { error: `Order ${orderId} was not found.` });
        return;
      }

      await orderRef.update({
        status,
        updatedAt: serverTimestamp(),
      });
    } catch (error) {
      console.error('Failed to update order status:', error);
      sendJson(response, 500, { error: 'Unable to update order status.' });
      return;
    }

    let messageId;
    try {
      messageId = await messaging.send({
        topic: 'orders',
        notification: {
          title: 'Order status updated',
          body: `Order ${orderId} is now ${status}.`,
        },
        data: { orderId, status },
      });
    } catch (error) {
      console.error('Order updated, but notification delivery failed:', error);
      sendJson(response, 502, {
        error: 'Order updated, but notification delivery failed.',
      });
      return;
    }

    sendJson(response, 200, {
      orderId,
      status,
      notificationId: messageId,
    });
  });
}

function startServer() {
  const serviceAccountPath = path.join(__dirname, 'serviceAccount.json');
  let serviceAccount;
  try {
    serviceAccount = require(serviceAccountPath);
  } catch (error) {
    throw new Error(
      `Add the Firebase Admin service account key at ${serviceAccountPath}.`,
      { cause: error },
    );
  }

  const { cert, initializeApp } = require('firebase-admin/app');
  const { FieldValue, getFirestore } = require('firebase-admin/firestore');
  const { getMessaging } = require('firebase-admin/messaging');
  const app = initializeApp({ credential: cert(serviceAccount) });
  const server = createStatusServer({
    db: getFirestore(app),
    messaging: getMessaging(app),
    serverTimestamp: FieldValue.serverTimestamp,
  });
  const host = process.env.HOST || '127.0.0.1';
  const port = Number(process.env.PORT || 3000);
  server.listen(port, host, () => {
    console.log(`Order status server listening on http://${host}:${port}`);
  });
}

if (require.main === module) {
  try {
    startServer();
  } catch (error) {
    console.error(error.message);
    process.exitCode = 1;
  }
}

module.exports = { createStatusServer, validStatuses };
