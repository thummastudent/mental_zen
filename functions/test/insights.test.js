const { test } = require('node:test');
const assert = require('node:assert');
const { getWeekId, makeInsight, FIXED_PROMPT } = require('../insights');

test('no insight with less than 3 entries', () => {
  assert.equal(makeInsight([]), null);
  assert.equal(makeInsight([{ mood: 5, tags: ['gym'] }, { mood: 4, tags: [] }]), null);
});

test('insight has the average mood, top tags and gym pattern', () => {
  const result = makeInsight([
    { mood: 5, tags: ['gym'] },
    { mood: 4, tags: ['gym', 'friends'] },
    { mood: 2, tags: ['school'] },
  ]);
  assert.equal(result.avgMood.toFixed(2), '3.67');
  assert.equal(result.topTags[0], 'gym');
  assert.match(result.summary, /better on entries tagged gym/);
  assert.doesNotMatch(result.summary, /school/);
});

test('no pattern when every entry has the same tag', () => {
  const result = makeInsight([
    { mood: 5, tags: ['gym'] },
    { mood: 4, tags: ['gym'] },
    { mood: 3, tags: ['gym'] },
  ]);
  assert.doesNotMatch(result.summary, /tagged/);
});

test('week starts on monday in new york time', () => {
  assert.equal(getWeekId(new Date('2026-12-13T20:00:00Z')), '2026-12-07');
  assert.equal(getWeekId(new Date('2026-12-14T03:00:00Z')), '2026-12-07');
  assert.equal(getWeekId(new Date('2026-12-14T06:00:00Z')), '2026-12-14');
});

test('prompt uses the pattern when there is one', () => {
  const better = makeInsight([
    { mood: 5, tags: ['gym'] },
    { mood: 4, tags: ['gym'] },
    { mood: 2, tags: ['school'] },
  ]);
  assert.match(better.prompt, /better with gym/);

  const lower = makeInsight([
    { mood: 1, tags: ['work'] },
    { mood: 2, tags: ['work'] },
    { mood: 5, tags: ['friends'] },
  ]);
  assert.match(lower.prompt, /lower with work/);
});

test('prompt falls back to the fixed one when there is no pattern', () => {
  const result = makeInsight([
    { mood: 3, tags: ['gym'] },
    { mood: 3, tags: ['gym'] },
    { mood: 3, tags: ['school'] },
  ]);
  assert.equal(result.prompt, FIXED_PROMPT);
});

test('entry text never shows up in the insight', () => {
  const result = makeInsight([
    { mood: 5, tags: ['gym'], text: 'secret one' },
    { mood: 4, tags: ['gym'], text: 'secret two' },
    { mood: 1, tags: ['school'], text: 'secret three' },
  ]);
  assert.doesNotMatch(JSON.stringify(result), /secret/);
});
