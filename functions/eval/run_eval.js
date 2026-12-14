const entries = require('./test_entries.json');
const { getBaselineTone, getToneFromScore, getConfidence } = require('../tone');
const { getScore } = require('../language');

const useAi = process.argv.includes('--ai');

function printResults(name, guesses) {
  const right = { positive: 0, neutral: 0, negative: 0 };
  let total = 0;
  const wrong = [];

  for (let i = 0; i < entries.length; i++) {
    const label = entries[i].label;
    if (guesses[i] === label) {
      right[label] = right[label] + 1;
      total = total + 1;
    } else {
      wrong.push('  ' + label + ' but guessed ' + guesses[i] + ': ' + entries[i].text);
    }
  }

  const percent = (total / entries.length) * 100;
  console.log('');
  console.log(name + ': ' + total + '/' + entries.length + ' (' + percent.toFixed(1) + '%)');
  console.log('positive ' + right.positive + '/20, neutral ' + right.neutral + '/20, negative ' + right.negative + '/20');
  console.log('wrong ones:');
  for (const line of wrong) {
    console.log(line);
  }
}

async function main() {
  const baseline = [];
  for (const entry of entries) {
    baseline.push(getBaselineTone(entry.text));
  }
  printResults('Baseline', baseline);

  if (!useAi) {
    console.log('');
    console.log('AI was not run. Use: npm run eval -- --ai');
    return;
  }

  const ai = [];
  const shown = [];
  let notSure = 0;
  for (let i = 0; i < entries.length; i++) {
    const score = await getScore(entries[i].text);
    const tone = getToneFromScore(score);
    ai.push(tone);

    if (getConfidence(score) === 'high') {
      shown.push(tone);
    } else {
      shown.push(baseline[i]);
      notSure = notSure + 1;
    }
  }
  printResults('AI', ai);
  printResults('What the app shows', shown);
  console.log('');
  console.log('not sure on ' + notSure + ' entries');
}

main().catch((e) => {
  console.log('AI run failed: ' + e.message);
  process.exit(1);
});
