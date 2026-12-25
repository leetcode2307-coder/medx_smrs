# MedX

**MedX** is a cross-platform Flutter smart medicine reminder app for Android, iOS, and web built with Firebase Authentication (Email/Password and Google Sign-In) and Cloud Firestore.  
It lets users manage medicines, schedules, and local reminders with real-time dose syncing, clean timings sheets, and responsive layouts across all screen sizes.  
Includes a Health Dashboard (adherence tracking, streaks, risk insights, and a 30-day activity heatmap) alongside customizable Light, Dark, and System themes.

## Features

- **Authentication (Web, Android, iOS)**
  - Email/Password sign-up, login, and password reset
  - Google Sign-In (with web popup → redirect fallback on restrictive mobile browsers)
  - Auth-state routing that keeps login/signup/onboarding flows in sync across accounts
  - Clear, user-friendly error handling for invalid credentials, network issues, and cancellations
- **Medicine & Schedule Management**
  - Add, edit, and delete medicines (Tablet, Capsule, Syrup, Injection, Drops) with dosage and schedule details
  - Support for **Daily**, **Specific Days**, and **Every X Hours** frequencies
  - Clean type-aware medicine tiles with a bottom sheet (via `⋮` or tap) showing live Firestore reminder timings, reminder **On/Off** status, and quick Edit/Delete actions
  - Daily local notifications on Android and iOS (safely guarded on web/desktop)
- **Health Dashboard**
  - Real-time **Streak**, **Taken**, and **Missed** stat cards
  - Semantic **Risk Level** banner (**Low** / **Medium** / **High**) with adherence insight
  - **Monthly Adherence** donut chart with centered percentage and clean Taken/Missed legend
  - **Medicine Activity** 30-day heatmap with a Less–More intensity legend
- **Responsive UI & Theming**
  - Responsive 2×2 feature card grid and mobile-safe layouts tested from `320px` phones to `1280px` desktops
  - Material 3 **Light**, **Dark**, and **System** themes selectable from **Drawer → Appearance** modal sheet, persisted with `SharedPreferences`
  - Vector Google logo and clean onboarding flow (3 pages)

## Project Structure

```text
lib/
├── main.dart                     # Firebase init, theme loader, auth/onboarding root gate
├── HomeScreen.dart               # Main screen, drawer (Analytics, Appearance, About, Logout)
├── firebase_options.dart         # FlutterFire platform configuration (web, android, ios)
├── auth/
│   ├── data/                     # AuthService & AuthRepository
│   ├── logic/                    # AuthController validation & error mapping
│   └── ui/                       # LoginScreen, SignupScreen, vector GoogleLogo
├── onboarding/                   # 3-step onboarding flow & SharedPreferences service
├── screens/
│   ├── add_medicine.dart         # Create/edit medicine & schedule form
│   ├── dashboard_screen.dart     # Health Dashboard (stats, adherence donut, heatmap)
│   └── about_screen.dart         # About MedX screen
├── services/
│   ├── medicine_service.dart     # Firestore CRUD & live schedule/log streams
│   ├── analytics_service.dart    # Real-time adherence, streak, risk, and heatmap stream
│   ├── notification_service.dart # Local notification scheduling (Android/iOS)
│   └── permission_service.dart   # Runtime notification permission helper (Android/iOS)
├── theme/
│   ├── app_theme.dart            # Material 3 light & slate dark themes
│   └── theme_controller.dart     # Persisted Light/Dark/System ThemeMode controller
└── widgets/
    ├── appearance_sheet.dart     # Appearance bottom sheet theme selector
    ├── feature_cards_grid.dart   # Responsive 2×2 Home feature card grid
    └── medicine_card.dart        # Medicine tile & timings/options bottom sheet
test/
├── auth_controller_test.dart     # Auth validation, error mapping & cancellation tests
├── dashboard_screen_test.dart    # Donut legend, empty state & responsive tests
├── feature_cards_grid_test.dart  # 2×2 layout & overflow tests (320px–1280px)
├── medicine_card_test.dart       # Schedule helpers & timings sheet tests
└── theme_test.dart               # WCAG contrast, persistence, sheet & dark-mode tests
```

## Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (developed/verified on Flutter `3.47.7`, Dart `3.13.5`)
- Firebase project configured for **Authentication** (Email/Password + Google) and **Cloud Firestore**
- Android SDK / Xcode for mobile builds (Chrome/Edge for web)

## Getting Started

1. Clone the repository:

   ```bash
   git clone https://github.com/leetcode2307-coder/medx_smrs.git
   cd medx_smrs
   ```

2. Install dependencies:

   ```bash
   flutter pub get
   ```

3. Run the app:

   ```bash
   # Web
   flutter run -d chrome

   # Or start a local web server
   flutter run -d web-server --web-port 8080 --web-hostname localhost

   # Connected Android/iOS device or emulator
   flutter run
   ```

## Firebase Configuration Notes

This repository is linked to Firebase project `medx-2d235` (`.firebaserc`, `firebase.json`, `lib/firebase_options.dart`, `android/app/google-services.json`, and `ios/Runner/GoogleService-Info.plist`).

- **To use your own Firebase project:** run `flutterfire configure`, enable **Email/Password** and **Google** sign-in in Firebase Console, and create a **Cloud Firestore** database.
- **Web deployments:** add your production domain (or LAN testing host) under **Firebase Console → Authentication → Settings → Authorized domains**.
- **Android Google Sign-In:** register the **SHA-1** and **SHA-256** fingerprints of whichever keystore signs your build in Firebase Console and refresh `android/app/google-services.json` (otherwise Android throws `"There was an error while trying to get your package certificate hash"`).
- **iOS builds:** ensure `ios/Runner/GoogleService-Info.plist` is included in the `Runner` target in Xcode; its `REVERSED_CLIENT_ID` URL scheme is already configured in `ios/Runner/Info.plist`.
- **Desktop builds:** `firebase_options.dart` currently configures `web`, `android`, and `ios` only.

## Building an Android APK

```bash
flutter build apk --release
```

The universal release APK (`arm64-v8a`, `armeabi-v7a`, `x86_64`, supporting **Android 7.0 / API 24 through Android 16**, including Android 13) is generated at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

- **Windows tip:** keep the project in an ASCII-only path (no non-ASCII characters) when building release APKs, because Dart's native snapshot/font-subset tools fail on non-ASCII paths on Windows.
- **Release signing:** `android/app/build.gradle.kts` currently uses the debug signing config for easy sideloading; configure a dedicated release keystore (and register its SHA-1/SHA-256 in Firebase) before publishing to the Play Store.

## Running Tests & Static Analysis

```bash
dart analyze
flutter test test/auth_controller_test.dart test/feature_cards_grid_test.dart test/theme_test.dart test/medicine_card_test.dart test/dashboard_screen_test.dart
```

## License

This project is licensed under the [MIT License](LICENSE).
