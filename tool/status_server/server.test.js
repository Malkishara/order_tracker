const assert = require('node:assert/strict');
const { test } = require('node:test');

const { createStatusServer } = require('./server');

async function startTestServer(t, { exists = true } = {}) {
  const calls = [];
  const db = {
    collection(name) {
      assert.equal(name, 'orders');
      return {
        doc(orderId) {
          return {
            async get() {
              return { exists };
            },
            async update(data) {
              calls.push({ type: 'update', orderId, data });
            },
          };
        },
      };
    },
  };
  const messaging = {
    async send(message) {
      calls.push({ type: 'send', message });
      return 'message-id';
    },
  };
  const server = createStatusServer({
    db,
    messaging,
    serverTimestamp: () => 'server-time',
  });
  await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
  const address = server.address();
  const baseUrl = `http://127.0.0.1:${address.port}`;

  t.after(() => new Promise((resolve) => server.close(resolve)));
  return { baseUrl, calls };
}

test('validates status before making Firebase changes', async (t) => {
  const { baseUrl, calls } = await startTestServer(t);
  const response = await fetch(`${baseUrl}/orders/ORD-LK-2401/status`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({ status: 'in_transit' }),
  });

  assert.equal(response.status, 400);
  assert.deepEqual(calls, []);
});

test('updates Firestore then notifies the orders topic', async (t) => {
  const { baseUrl, calls } = await startTestServer(t);
  const response = await fetch(`${baseUrl}/orders/ORD-LK-2401/status`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({ status: 'confirmed' }),
  });

  assert.equal(response.status, 200);
  assert.deepEqual(calls.map((call) => call.type), ['update', 'send']);
  assert.equal(calls[0].data.status, 'confirmed');
  assert.equal(calls[0].data.updatedAt, 'server-time');
  assert.equal(calls[1].message.topic, 'orders');
  assert.equal(calls[1].message.data.orderId, 'ORD-LK-2401');
  assert.equal(calls[1].message.data.status, 'confirmed');
});

test('returns not found without sending a notification', async (t) => {
  const { baseUrl, calls } = await startTestServer(t, { exists: false });
  const response = await fetch(`${baseUrl}/orders/missing/status`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({ status: 'delivered' }),
  });

  assert.equal(response.status, 404);
  assert.deepEqual(calls, []);
});

test('rejects invalid JSON and unsupported methods', async (t) => {
  const { baseUrl } = await startTestServer(t);
  const invalidJson = await fetch(`${baseUrl}/orders/ORD-LK-2401/status`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: '{',
  });
  const wrongMethod = await fetch(`${baseUrl}/orders/ORD-LK-2401/status`);

  assert.equal(invalidJson.status, 400);
  assert.equal(wrongMethod.status, 405);
});
