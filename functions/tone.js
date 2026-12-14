const words = require('./words.json');

function getBaselineTone(text) {
  const list = text.toLowerCase().split(/[^a-z]+/);
  let happy = 0;
  let sad = 0;

  for (let i = 0; i < list.length; i++) {
    if (words.happy.includes(list[i])) {
      happy = happy + 1;
    }
    if (words.sad.includes(list[i])) {
      sad = sad + 1;
    }
  }

  if (happy > sad) {
    return 'positive';
  }
  if (sad > happy) {
    return 'negative';
  }
  return 'neutral';
}

function getToneFromScore(score) {
  if (score >= 0.25) {
    return 'positive';
  }
  if (score <= -0.25) {
    return 'negative';
  }
  return 'neutral';
}

function getConfidence(score) {
  const size = Math.abs(score);
  if (size > 0.15 && size < 0.35) {
    return 'low';
  }
  return 'high';
}

module.exports = { getBaselineTone, getToneFromScore, getConfidence };
