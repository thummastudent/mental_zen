# Mental Zen

A private journal app for CSC 4360. You write entries, pick a mood from 1 to 5, add tags and an optional photo, and see how your mood changes over time.

**Team Annepu Thumma:** Saurav Annepu and Deepak Thumma (undergraduate track)

Mental Zen is not medical care. If you are in crisis, call or text 988.

## Firebase services

| Service | What it does here |
|---|---|
| Auth | email and password login |
| Firestore | entries, insights and profile, with offline persistence |
| Storage | entry photos |
| Cloud Functions | `checkTone`, `updateInsights`, `sendReminders` |
| Cloud Messaging | daily reminder |
| Remote Config | `tone_check_on` shows or hides the tone check, `reminder_text` changes the reminder message |
| Analytics | which screens get opened, never entry text |
| Crashlytics | crash reports on Android |

## Folders

- `lib/models` data classes
- `lib/services` Firebase calls and the app's baseline tone check
- `lib/providers` login and theme state (Provider)
- `lib/screens` the screens
- `functions` Cloud Functions and their tests
- `functions/eval` the 60 entry tone test set

More about the AI feature is in [AI_FEATURE.md](AI_FEATURE.md) and our AI use is in [AI_Usage_Log.md](AI_Usage_Log.md). The demo steps are in [DEMO.md](DEMO.md).

## Setup

You need Flutter, Node 22, Java 21 and the Firebase CLI.

1. Make a Firebase project and turn on email/password login, Firestore and Storage.
2. The Firebase config files are not in the repo. Make them with:
   ```
   flutterfire configure
   ```
3. Run the app:
   ```
   flutter pub get
   flutter run
   ```

## Deploying

The project has to be on the Blaze plan and have the Cloud Natural Language API turned on.

```
cd functions
npm install
cd ..
firebase deploy --only firestore:rules,storage,functions --project YOUR_PROJECT_ID
```

Then add `tone_check_on` (boolean) and `reminder_text` (string) in Remote Config. No API key is needed because the function uses its own service account.

## Tests

```
flutter test
cd functions
npm test
npm run test:emulator
npm run eval
```

- `npm test` checks the tone, insights and reminder time logic
- `npm run test:emulator` checks the Firestore and Storage rules (user B can't read user A) and runs the real functions in the emulator

## Known limits

- Reminders and weeks use New York time for everyone.
- New photos need internet. Text entries work offline and sync later.
- Insights need at least 3 entries in the week.
- Remote Config changes show up the next time the app is opened.
