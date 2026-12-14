# Mental Zen

**CSC 4360 Section 004 - Final Group Project (Team Annepu Thumma)**
Team Members: Saurav Annepu & Deepak Thumma

## Overview
Mental Zen is a private Flutter + Firebase journaling app where students log daily entries, mood ratings (1-5), tags (sleep, school, gym), and optional photos. Cloud Functions run an AI Tone Check and generate weekly insights, while Firestore offline persistence enables journaling in airplane mode.

Non-Clinical Disclosure: Mental Zen is a wellness journaling tool, not medical or clinical care. If you are in crisis, call or text 988.

## Team Ownership
- Deepak Thumma: Authentication & session flow, 8 core UI screens & navigation, fl_chart mood trends & calendar, Firestore/Storage data layer, offline persistence, security rules, and account/data deletion.
- Saurav Annepu: Featured AI Logic (Tone Check + keyword baseline + 60-entry evaluation), Cloud Functions, FCM reminders, Remote Config, Analytics, Crashlytics, and AI_FEATURE.md.

## Setup & Run
1. Install Flutter SDK (>=3.4.0), Firebase CLI, and FlutterFire CLI.
2. Run `flutter create --project-name mental_zen .` to generate `android/` and `ios/` folders.
3. Run `flutter pub get`.
4. Run `flutterfire configure` to generate `lib/firebase_options.dart` and pass `DefaultFirebaseOptions.currentPlatform` in `lib/main.dart`.
5. Deploy rules: `firebase deploy --only firestore:rules,storage`.
6. Run `flutter analyze`, `flutter test`, and `flutter run`.
