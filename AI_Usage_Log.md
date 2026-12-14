# AI Usage Log

## Saurav: AI feature, Cloud Functions, insights, docs

**Tool:** Claude (Claude Code), Dec 13, 2026

Claude wrote the first version of everything in this table from our proposal. I asked for simple code at the level of our class.

| Part | What Claude made | How it was checked |
|---|---|---|
| Firestore rules | fixed two bugs: entries could not be edited after the tone was added, and insights could not be deleted | 6 Firestore rules tests, and 2 of them fail on the old rules |
| Storage rules tests | tests that only the owner can see or upload photos | 3 tests in the emulator |
| Tone Check | `checkTone`, keyword baseline, confidence cutoffs, Entry Detail text | unit tests and emulator tests |
| Weekly insights | `updateInsights` and the summary text | unit tests and an emulator test at 2 and 3 entries |
| Daily reminder | `sendReminders` and saving the device token | unit test for the time only, not tested on a device yet |
| Remote Config, Analytics, Crashlytics | setup code in the app | `flutter analyze` only, not tested with real Firebase yet |
| Offline save | save no longer waits forever with no internet | not tested in airplane mode yet |
| Test set | all 60 entries and labels | baseline was run on it, AI was not run yet |
| Settings and logout fixes | reminder default, removing the token on logout, error when deleting the account fails | `flutter analyze` only, not tested on a device yet |
| Docs | README, AI_FEATURE, DEMO and this log | |

**Claude's mistakes that were found while testing:**
- The newest firebase-admin version did not load in the Firebase CLI, so it was changed to version 13.
- The week start code got stuck in an endless loop because of a date format, so it was rewritten.

**What I changed or rejected:** TODO Saurav

**What I checked myself:** TODO Saurav

## Deepak: UI screens, Firestore data layer, login, charts

TODO Deepak
