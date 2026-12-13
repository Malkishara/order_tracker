# Order Tracker

Flutter app for merchants to track customer shipments.

The dashboard summarizes order and payment totals with a status pie chart.
Browse orders by pending, processing, shipped, delivered, or cancelled status;
each order includes its route on an OpenStreetMap view, payment details, and
editable remarks. Download Excel exports the orders through the platform share
sheet. The in-memory repository ships with six Sri Lankan sample orders.

## Run

Without a configured API, sign in with the local demo account:

- Email: `merchant@demo.com`
- Password: `Demo@1234`

To use an API, pass its base URL at build/run time:

```shell
flutter run --dart-define=API_URL=https://your-api.example.com
```

The app posts JSON containing `email` and `password` to
`<API_URL>/login`. Any successful 2xx response completes sign-in. For failures,
the app displays the response's `message` or `error` field when available.

## Verify

```shell
flutter test
flutter analyze
```
