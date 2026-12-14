# Order Tracker

Flutter app for merchants to track customer shipments.

The dashboard summarizes order and payment totals, with a detailed status
statistics view. Browse orders by draft, confirmed, cancelled, delivered,
partially delivered, rescheduled, or failed status. Each order includes its
route on an OpenStreetMap view, payment details, and editable remarks. Download
Excel exports the orders through the platform share sheet. The app ships with
eight Sri Lankan sample orders.

## Firebase setup

The generated `lib/firebase_options.dart` configures the `order-tracker-bb94e`
project for Android and web. For a fresh setup:

1. In Firebase Console, create or select the project and create a Cloud
   Firestore database.
2. If the generated platform configuration needs refreshing, run:

   ```shell
   flutterfire configure --project=order-tracker-bb94e --platforms=android,web
   ```

3. Fetch Flutter dependencies and run the app with `flutter pub get` and
   `flutter run`.

The Firestore repository streams `orders`, seeds the eight sample orders when
that collection is empty, and stores shared workbook bytes as documents in
`exports`.

The current email/password sign-in is not Firebase Authentication. Configure
Firestore security rules for your deployment before using real order data; do
not leave the database in test mode. Client access requires an authenticated
identity in those rules, so a production deployment should connect the sign-in
flow to Firebase Authentication or route client reads/writes through a trusted
backend.

On Android, the app requests notification permission and subscribes to the
`orders` topic. Web uses Firestore but skips Firebase Messaging.

## Status notification server

The local Node server uses Firebase Admin credentials from
`tool/status_server/serviceAccount.json`. Generate a private key from Firebase
Project Settings > Service accounts and place it at that path. The file is
gitignored; never commit or share it.

```shell
cd tool/status_server
npm install
npm test
npm start
```

By default the server binds to `127.0.0.1:3000`. To update an order from
Postman, send:

```http
POST http://127.0.0.1:3000/orders/ORD-LK-2401/status
Content-Type: application/json

{"status":"delivered"}
```

Valid statuses are `draft`, `confirmed`, `cancelled`, `delivered`,
`partiallyDelivered`, `rescheduled`, and `failedToDeliver`. The server writes
the new status to Firestore before publishing a notification to the `orders`
topic. Add authentication before exposing this development endpoint beyond
localhost.

## Run

Without a configured API, sign in with the local demo account:

- Email: `merchant@demo.com`
- Password: `Demo@1234`

To use an API, pass its base URL at build/run time. The app posts JSON
containing `email` and `password` to `<API_URL>/login`. Any successful 2xx
response completes sign-in. For failures, the app displays the response's
`message` or `error` field when available.

### Postman mock server

Mock URL: `https://d747d914-f3bc-44ec-b941-711b2dc5f3ec.mock.pstmn.io`

```shell
flutter run --dart-define=API_URL=https://d747d914-f3bc-44ec-b941-711b2dc5f3ec.mock.pstmn.io
```

The mock returns `200` with a demo token for `POST /login`, whatever
credentials are sent.

## Verify

```shell
flutter test
flutter analyze
```

## Implementation approach

- **State management:** BLoC. `AuthBloc` handles sign-in and `OrdersBloc`
  handles loading, remarks and Excel export.
- **Structure:** code is grouped by feature (`auth`, `splash`, `dashboard`,
  `orders`, `tracking`), with shared theme and widgets in `lib/core`.
- **Data layer:** screens depend on repository interfaces, so implementations
  can be swapped, including in tests.
- **UI:** based on the provided Figma design, with reusable widgets.
- **Backend:** Cloud Firestore for orders and exports, Firebase Cloud Messaging
  for notifications, a Postman mock server for login, and a small Node server to
  change an order's status.
- **Tools:** AI coding assistants were used during development.

## Challenges

- Setting up Flutter and the Android tools with limited disk space; the emulator
  and Gradle caches were moved to another drive.
- Gradle running out of memory, fixed in `android/gradle.properties`.
- Matching the Figma layout without card overflow.

## Requirement coverage

### Covered

- Splash screen with logo, and email/password login with validation
- Dashboard with order, finance and status statistics
- Orders listed by status
- Excel download, with a copy stored in Firestore
- Viewing and adding remarks
- Order location and route on a map (OpenStreetMap)
- Push notification handling and a status update API (for Postman)
- Postman mock server for login
- Unit and widget tests

### Partly covered or not covered

- The Postman mock accepts any credentials. Without `API_URL`, login is checked
  against the local demo account.
- Push notifications are Android only and have not been verified end to end.
- Order and invoice history are built from the current status. No dated history
  is stored.
- "Remember Me" and "Forgot password?" are interface demos only.
- Order routes and positions are sample data, not live GPS.