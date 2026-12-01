# e-Hailer

Flutter logistics app for express deliveries and parcel consignments. This branch
preserves the Antigravity handoff at `3bacce3`, with local Firebase configuration.

## Run the B2 tracking lesson

This demo runs separately from the historical Firebase app. Keep this Flutter
checkout and the [mock API repository](https://github.com/Lekki369/e_hailer-backend)
next to each other.

In the backend terminal, use Node.js 24 and start the API.

```sh
npm run dev
```

In the Flutter terminal, launch the lesson in Chrome.

```sh
flutter pub get
flutter run -d chrome -t lib/main_mock.dart
```

Try `DEMO-1001` for an in-transit parcel, `DEMO-1002` for a delivered parcel,
and `DEMO-9999` for a missing parcel. To use the
[deployed Netlify API](https://ehailer.netlify.app/api/v1/tracking/DEMO-1001),
start the demo with its public origin.

```sh
flutter run -d chrome -t lib/main_mock.dart \
  --dart-define=MOCK_API_BASE_URL=https://ehailer.netlify.app
```

Follow the [codebase walkthrough](docs/DEVELOPER_GUIDE.md#learn-the-codebase)
to see why each layer exists and where to read next.

## Run the historical app locally

Install the Flutter SDK and run `flutter pub get`. To start the historical app, use
a Firebase development project with Authentication and Cloud Firestore enabled.

Put your public Firebase client values in an ignored `.env.local.json`. Provide
`FIREBASE_PROJECT_ID`, `FIREBASE_MESSAGING_SENDER_ID`, and the API key and app ID
for the platform you will run, such as `FIREBASE_WEB_API_KEY` and
`FIREBASE_WEB_APP_ID`. See [Firebase options](lib/firebase_options.dart)
for optional fields and the Android and iOS names.

```sh
flutter run -d chrome --dart-define-from-file=.env.local.json
```

For Android native Firebase setup, place the development app's
`google-services.json` in `android/app`. For web background notifications, add an
ignored `web/firebase-client-config.js` that assigns your Web Firebase client
configuration to `self.E_HAILER_FIREBASE_CONFIG`. Keep server credentials out of
Flutter build defines.

Use a development project to study the historical Firebase flows. The
original Firestore rules are part of the
[Antigravity baseline](https://github.com/Lekki369/e_hailer/blob/main/firestore.rules).
Read the [developer guide](docs/DEVELOPER_GUIDE.md) and
[architecture](docs/ARCHITECTURE.md) for the source layout.
