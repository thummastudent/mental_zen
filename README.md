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

More about the AI feature is in [AI_FEATURE.md](AI_FEATURE.md) and our AI use is in [AI_Usage_Log.md](AI_Usage_Log.md). The demo steps are in [DEMO.md](DEMO.md) and the slides are in [Mental_Zen_Slides.pptx](Mental_Zen_Slides.pptx).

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

## Try the app

Install the APK from the [Releases page](https://github.com/thummastudent/mental_zen/releases). It was tested on an Android 17 emulator (Medium Phone). Open it and sign up with any made up email and a password of 6 or more characters.

## How it works

1. A screen calls a file in `lib/services`, which writes to Firestore.
2. Firestore starts `checkTone` and `updateInsights`.
3. The functions save their results in Firestore.
4. The app is listening to Firestore, so the screen updates by itself.

Data is saved in `users/{uid}`, `users/{uid}/entries` and `users/{uid}/insights`.

## Security

- The rules only let you read and write your own data, and the same for photos.
- The app can't write the AI fields or create insights. Only the Cloud Functions can.
- No API key is in the repo for the AI.
- If two devices edit the same entry, the last save that reaches Firestore wins.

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
- There is one reminder a day at the time you pick. Changing the time to later the same day can send another one.
- The release build has code shrinking turned off, because the app would not open with it on.
- Remote Config changes show up the next time the app is opened.
