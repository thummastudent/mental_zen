const MIN_ENTRIES = 3;
const FIXED_PROMPT = 'What is one thing from this week you want to remember?';

function getWeekStart(date) {
  const dayText = date.toLocaleDateString('en-US', { timeZone: 'America/New_York' });
  const parts = dayText.split('/');
  const month = Number(parts[0]);
  const dayNum = Number(parts[1]);
  const year = Number(parts[2]);

  const day = new Date(Date.UTC(year, month - 1, dayNum, 12));
  let daysBack = day.getUTCDay() - 1;
  if (daysBack < 0) {
    daysBack = 6;
  }
  day.setUTCDate(day.getUTCDate() - daysBack);
  return day;
}

function getWeekId(date) {
  return getWeekStart(date).toISOString().substring(0, 10);
}

function makeInsight(entries) {
  if (entries.length < MIN_ENTRIES) {
    return null;
  }

  let total = 0;
  const counts = {};
  const moods = {};

  for (const entry of entries) {
    total = total + entry.mood;

    const tags = entry.tags || [];
    for (const tag of tags) {
      if (!counts[tag]) {
        counts[tag] = 0;
        moods[tag] = 0;
      }
      counts[tag] = counts[tag] + 1;
      moods[tag] = moods[tag] + entry.mood;
    }
  }

  const avgMood = total / entries.length;

  const allTags = Object.keys(counts);
  allTags.sort((a, b) => counts[b] - counts[a]);
  const topTags = allTags.slice(0, 3);

  let prompt = FIXED_PROMPT;
  let summary = 'You wrote ' + entries.length + ' entries this week and your average mood was ' + avgMood.toFixed(1) + '.';

  for (const tag of topTags) {
    const other = entries.length - counts[tag];
    if (counts[tag] >= 2 && other >= 1) {
      const tagAvg = moods[tag] / counts[tag];
      const otherAvg = (total - moods[tag]) / other;

      if (tagAvg - otherAvg >= 0.5) {
        summary = summary + ' Your mood was usually better on entries tagged ' + tag + '.';
        if (prompt === FIXED_PROMPT) {
          prompt = 'Your mood was usually better with ' + tag + '. What about it helped?';
        }
      }
      if (otherAvg - tagAvg >= 0.5) {
        summary = summary + ' Your mood was usually lower on entries tagged ' + tag + '.';
        if (prompt === FIXED_PROMPT) {
          prompt = 'Your mood was usually lower with ' + tag + '. What would make it a little easier?';
        }
      }
    }
  }

  return { avgMood: avgMood, topTags: topTags, summary: summary, prompt: prompt };
}

module.exports = { getWeekStart, getWeekId, makeInsight, FIXED_PROMPT };
