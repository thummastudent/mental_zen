# AI Usage Log

## Saurav: AI feature, Cloud Functions, insights, docs

**Tool:** Claude (Claude Code), Dec 13, 2026

Claude wrote the first version of everything in this table from our proposal. I asked for simple code at the level of our class.

| Part | What Claude made | How it was checked |
|---|---|---|
| Firestore rules | fixed two bugs: entries could not be edited after the tone was added, and insights could not be deleted | 6 Firestore rules tests, and 2 of them fail on the old rules |
| Storage rules tests | tests that only the owner can see or upload photos | 3 tests in the emulator |
| Tone Check | `checkTone`, keyword baseline, confidence cutoffs, Entry Detail text | unit tests, emulator tests, and Claude checked it in the live app on the Android emulator |
| Weekly insights | `updateInsights` and the summary text | unit tests and an emulator test at 2 and 3 entries |
| Daily reminder | `sendReminders` and saving the device token | unit test for the time only, not tested on a device yet |
| Remote Config, Analytics, Crashlytics | setup code in the app | the app opens with them on the Android emulator, turning the tone check off was not tested |
| Offline save | save no longer waits forever with no internet | Claude saved entries in airplane mode on the Android emulator, and they synced after the internet came back |
| Test set | all 60 entries and labels | baseline got 33/60 and the AI got 45/60 |
| Reflection prompt | the question on the Insights screen and its fallback | 3 unit tests |
| Settings and logout fixes | reminder default, removing the token on logout, error when deleting the account fails | `flutter analyze` only, not tested on a device yet |
| Docs | README, AI_FEATURE, DEMO, slides, video script and this log | |

**Claude's mistakes that were found while testing:**
- The first release APK crashed when it opened. Claude only checked that it built, and found the crash after running it on the emulator.
- The newest firebase-admin version did not load in the Firebase CLI, so it was changed to version 13.
- The week start code got stuck in an endless loop because of a date format, so it was rewritten.

**What I changed or rejected:** TODO Saurav

**What I checked myself:** TODO Saurav

## Deepak: UI screens, Firestore data layer, login, charts

I used Gemini primarily to plan the architecture of the core screen layout and Firestore database. 

Prompt Used:

@Gemini Notebook. I'm working on finishing the 2nd project for my Mobile App Development class on a Mental Zen app.

My side of the project is to do the following:

Authentication & Session Flow: 
- Email/password sign-up and sign-in, forgot password / password change support, 
- clean sign-out routing via auth state, and error messages on bad credentials (such as wrong password).

Core Screens & Navigation:
  - Login / Sign Up screen
  - Bottom navigation across Home, History, Trends, and Settings, with New Entry, Entry Detail, and Insights opening on top with a back button
  - Home: Today's mood picker (1–5 scale), journal streak, and button to write an entry
  - New Entry: Text box (block empty entries), mood picker/slider, tag chips (e.g., sleep, school, gym), optional photo picker/upload progress, and Save
  - Entry Detail: Full entry, user-selected mood, tone check label/confidence/score from the backend, and Edit / Delete actions
  - History: Search and filter by mood or tag, showing "No entries yet" when empty
  - Trends: Mood calendar and weekly chart (fl_chart) matching saved moods after relaunch (empty calendar when no entries exist), plus a button to open Insights
  - Settings: Reminder time, dark mode toggle, delete account (deleting user entries and photos), logout, and the 988 crisis line / non-clinical disclosure

 Firestore & Storage Layer:
  - Schema under users/{uid} (name, email, createdAt, reminderTime), users/{uid}/entries (text, mood, tags, photoUrl, createdAt, plus AI fields written by Cloud Functions), and users/{uid}/insights (weekStart, avgMood, topTags, summary)
  - Firestore offline persistence enabled so airplane-mode entries appear immediately and sync on reconnect
  - Firestore & Storage security rules restricting access to users/{uid} and keeping AI fields server-written
  - Cloud Storage photo upload/display tied to entries

Can you generate a Google Doc that is organized by logical commits and a general file structure for this project?

Beyond this, the Gemini extension in VSCode was used lightly for small debugging fixes.  