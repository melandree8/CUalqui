# PaySpeaker

PaySpeaker is an Android-first Flutter app that reads supported Yape, Plin, and bank payment notifications aloud and keeps a local payment history for a small business.

## Features

- Reads payment notifications through Android's notification listener service.
- Parses incoming payment amount, sender, and payment method; ignores recognized outgoing transfers.
- Announces payments using Android text-to-speech and the user's phrase and voice settings.
- Saves payment history and business settings locally on the device.
- Supports PIN login and optional biometric verification.

## Requirements

- Flutter and Dart versions matching `pubspec.yaml`.
- Android Studio or Android SDK for Android builds.
- Notification access enabled by the user for payment capture.

## Run locally

```bash
flutter pub get
flutter run
```

Run the static analyzer with:

```bash
flutter analyze
```

## Privacy and limitations

Payment notification text is read locally on the device to extract payment details. The app stores payment history and settings locally and does not currently use a backend service. Android notification access can expose notification contents to the app, so enable it only on a device where PaySpeaker is trusted. Raw notification text is not written to Android logs.

The current PIN implementation stores the PIN in `SharedPreferences`; move it to platform-backed secure storage before using this build with real sensitive information. Release signing is also not configured and must be set up before distributing a production build.
