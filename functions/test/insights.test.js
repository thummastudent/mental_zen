const { test } = require('node:test');
const assert = require('node:assert');
const { getWeekId, makeInsight } = require('../insights');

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
