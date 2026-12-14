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
| AI | 17/20 | 13/20 | 15/20 | 45/60 (75.0%) |
| What the app shows | 17/20 | 14/20 | 15/20 | 46/60 (76.7%) |

The AI was run once on Dec 13, 2026. It was "not sure" on 6 of the 60 entries. The AI beat the baseline overall, but the baseline was better on neutral entries.

## Failure cases for the AI

- **Sarcasm:** "great, another exam tomorrow" got 0.90 in the live app, so it is wrong and still says high confidence. High confidence only means the score is far from a cutoff. It does not mean the AI is right.
- **Plain entries:** "updated my laptop and organized my files" is neutral but the AI said positive.
- **Missed feelings:** "i'm overwhelmed with everything due this week" is negative but the AI said positive. The baseline got this one right.

## Failure cases for the baseline

- **Sarcasm:** "great, another exam tomorrow" is negative but the baseline says positive because of "great".
- **Negation:** "i was not happy with how the presentation went" is negative but it only sees "happy".
- **No keywords:** "my car broke down and i missed my shift" is negative but none of the words are on the list, so it says neutral.
- **Other meanings:** "good amount of reading to get through this week" is neutral but it counts "good".

## The 5 proposal test cases

| Case | How it is checked |
|---|---|
| Normal | baseline positive in `tone.test.js`, AI positive in the `--ai` run and the live app |
| Neutral | baseline neutral in `tone.test.js`, AI neutral in the `--ai` run and the live app |
| Invalid (empty entry) | `widget_test.dart` |
| Failure (API off) | `triggers.test.js` and `tone_test.dart` |
| Sarcasm counterexample | both get it wrong, in `tone.test.js` and the `--ai` run |

## Limits

- 60 short entries is a small test set, and real entries can be longer and more mixed.
- The same tool wrote the word list and the entries, so the baseline score could be a little biased.
- It only works for English.
- If the API fails, that entry keeps the baseline until its text is edited.
- Tone is not a diagnosis and the app does not treat it like one.

## Privacy

Entry text is sent from the Cloud Function to Google's API. It is never put in Analytics or in the function logs. Firestore rules stop the app from writing the AI fields.

# Reflection prompt (MEN-U2)

The Insights screen also shows a short question to think about. It is made by simple rules in `functions/insights.js`, not by a language model.

**Input:** moods and tags from this week's entries. It never uses the entry text.

**Output:** one question.

| Case | What it shows |
|---|---|
| A tag has a better mood by 0.5 or more | "Your mood was usually better with gym. What about it helped?" |
| A tag has a lower mood by 0.5 or more | "Your mood was usually lower with school. What would make it a little easier?" |
| No clear pattern | the fixed question |
| Less than 3 entries | no pattern at all, only "Not enough data yet" and the fixed question |

**Baseline:** the fixed question "What is one thing from this week you want to remember?"

**Check:** there are 3 fixed test cases in `insights.test.js`. The prompt named the real pattern in both cases that had one, and used the fixed question in the case that did not. The fixed question never names a pattern. This only shows it is more specific. We did not ask real users if it is more useful.

**Privacy:** a test puts the word "secret" in the entry text and checks that it never shows up in the insight.

**Not a diagnosis:** the screen says these are simple patterns and not a diagnosis or medical advice.

**Failure case:** it only compares averages. With few entries one really bad day can make a tag look bad, and it does not show that the tag caused the mood.
