# Demo Script

Use a made up account and made up entries only. The video should be 20 to 25 minutes and both of us have to talk.

## Before recording

- Functions and rules are deployed, or say in the video that the emulator is being used.
- Make a second account for the privacy part.
- Put the app in the background for the reminder part.

## Steps

| # | Who | What to do | What should happen |
|---|---|---|---|
| 1 | Deepak | log in with a wrong password, then the right one | error first, then Home |
| 2 | Deepak | save an empty entry | it is blocked with an error |
| 3 | Deepak | save an entry with a mood, tags and a photo | it shows in History, Firestore and Storage |
| 4 | Deepak | search and filter in History | only matching entries show |
| 5 | Deepak | open Trends | calendar and chart match the moods |
| 6 | Saurav | save "had a great day at the gym and hung out with friends" | Entry Detail shows the tone |
| 7 | Saurav | edit it to "had a terrible day" | the tone changes |
| 8 | Saurav | save "great, another exam tomorrow" | both the AI and the baseline say positive, which is wrong |
| 9 | Saurav | open Insights with 2 entries, then add a third | "Not enough data yet", then the summary and a question to think about |
| 10 | Saurav | turn off `tone_check_on` in Remote Config, wait a minute and reopen the app | the tone box is gone |
| 11 | Saurav | set the reminder 2 minutes ahead (New York time) | the notification shows up |
| 12 | Both | write an entry in airplane mode, then reconnect | it shows right away and syncs after |
| 13 | Both | log in as the second account | none of the first account's entries show |
| 14 | Both | run the tests and show the eval results | matches AI_FEATURE.md |
| 15 | Both | limits and what we would do next | |

## Evidence for each feature

"Demo" means it still has to be shown in the video.

| Feature | Automated test | Demo step |
|---|---|---|
| Login | `widget_test.dart` (bad email and short password only) | 1 |
| Entries | `widget_test.dart` (empty entry), `rules.test.js` | 2, 3 |
| Photos | `storage.test.js` | 3 |
| History search and filter | none | 4 |
| Mood trends | none | 5 |
| Tone check | `tone.test.js`, `tone_test.dart`, `triggers.test.js` | 6, 7, 8 |
| Weekly insights | `insights.test.js`, `triggers.test.js` | 9 |
| Remote Config | none | 10 |
| Daily reminder | `reminder.test.js` (time only) | 11 |
| Offline challenge | none | 12 |
| Privacy challenge | `rules.test.js`, `storage.test.js` | 13 |
