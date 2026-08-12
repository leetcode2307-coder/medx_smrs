# MedX

MedX is a Flutter mobile application for managing medicine reminders and schedules. The app uses Firebase for authentication and data storage.

## Features

- Add medicines and schedule reminders
- Receive local notifications for medication times
- Connect to the medicine box
- Sign in with Firebase Authentication
- Store schedule and medicine data in Firebase Firestore

## Prerequisites

- Flutter SDK installed
- Android Studio or Xcode installed for platform-specific tooling
- A connected device or emulator
- Firebase configured for the Android and iOS apps

## Install

1. Clone the repository:

```bash
git clone <repository-url>
cd medx
```

2. Install Flutter dependencies:

```bash
flutter pub get
```

## Run the app

Run the app on the connected device or emulator:

```bash
flutter run
```

To target a specific device:

```bash
flutter run -d <device-id>
```

## Notes

- This repository contains the Flutter mobile application only.
- Firebase configuration files should be set up in the `android` and `ios` folders before running.
