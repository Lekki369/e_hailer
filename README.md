# e-Hailer

Flutter logistics app for express deliveries and parcel consignments. This branch
preserves the Antigravity handoff at `3bacce3`, with local Firebase configuration.

## Local development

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

Use a development project to study the historical Firebase flows.
Read the [developer guide](docs/DEVELOPER_GUIDE.md) and
[architecture](docs/ARCHITECTURE.md) for the source layout.
