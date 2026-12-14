# Tone Check

When you save an entry, the `checkTone` Cloud Function checks if the text sounds positive, neutral or negative. Entry Detail shows the result next to the mood you picked yourself.

## Inputs and outputs

**Input:** the entry text. The mood, tags, photo and name are not sent.

**Output saved on the entry:**

| Field | What it is |
|---|---|
| aiTone | positive, neutral or negative (null if the API failed) |
| aiScore | number from -1 to 1 from the Google Cloud Natural Language API |
| aiConfidence | high, low, or not sure if the API failed |
| baselineTone | result from the keyword baseline |

## How it decides

- score of 0.25 or more is positive
- score of -0.25 or less is negative
- anything in between is neutral
- if the score is close to a cutoff (between 0.15 and 0.35 away from 0), confidence is low

We picked these cutoffs by hand. They were not tuned on the test set.

## Baseline

The baseline counts happy words and sad words from `functions/words.json` and picks whichever has more. A tie is neutral. The app has the same list, so it can still show a result offline. A test checks that both lists match.

## Fallback

If the API fails, there is no internet, or confidence is low, the app shows the baseline result and marks it "not sure". Charts only use the mood the user picked, so a wrong tone never changes the trends.

## Test set

`functions/eval/test_entries.json` has 60 made up entries: 20 positive, 20 neutral and 20 negative. There is no real journal data in it. Claude drafted the entries and labels (see AI_Usage_Log.md).

Run it from the `functions` folder:

```
npm run eval
npm run eval -- --ai
```

The second one needs Google Cloud credentials for a project with the Natural Language API turned on.

## Results

The metric is accuracy, meaning how many labels were right out of 60.

| | Positive | Neutral | Negative | Total |
|---|---|---|---|---|
| Baseline | 7/20 | 19/20 | 7/20 | 33/60 (55.0%) |
| AI | not run yet | not run yet | not run yet | not run yet |
| What the app shows | not run yet | not run yet | not run yet | not run yet |

## Failure cases for the baseline

- **Sarcasm:** "great, another exam tomorrow" is negative but the baseline says positive because of "great".
- **Negation:** "i was not happy with how the presentation went" is negative but it only sees "happy".
- **No keywords:** "my car broke down and i missed my shift" is negative but none of the words are on the list, so it says neutral.
- **Other meanings:** "good amount of reading to get through this week" is neutral but it counts "good".

## The 5 proposal test cases

| Case | How it is checked |
|---|---|
| Normal | baseline positive in `tone.test.js`, AI side needs the `--ai` run |
| Neutral | baseline neutral in `tone.test.js`, AI side needs the `--ai` run |
| Invalid (empty entry) | `widget_test.dart` |
| Failure (API off) | `triggers.test.js` and `tone_test.dart` |
| Sarcasm counterexample | baseline gets it wrong in `tone.test.js`, AI side needs the `--ai` run |

## Limits

- 60 short entries is a small test set, and real entries can be longer and more mixed.
- The same tool wrote the word list and the entries, so the baseline score could be a little biased.
- It only works for English.
- If the API fails, that entry keeps the baseline until its text is edited.
- Tone is not a diagnosis and the app does not treat it like one.

## Privacy

Entry text is sent from the Cloud Function to Google's API. It is never put in Analytics or in the function logs. Firestore rules stop the app from writing the AI fields.
