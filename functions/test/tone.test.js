const { test } = require('node:test');
const assert = require('node:assert');
const { getBaselineTone, getToneFromScore, getConfidence } = require('../tone');

test('baseline says positive for a good day', () => {
  const tone = getBaselineTone('had a great day at the gym and hung out with friends');
  assert.equal(tone, 'positive');
});

test('baseline says neutral when there are no mood words', () => {
  assert.equal(getBaselineTone('went to class and then did homework'), 'neutral');
});

test('baseline says neutral on a tie and on empty text', () => {
  assert.equal(getBaselineTone('good morning but a bad night'), 'neutral');
  assert.equal(getBaselineTone(''), 'neutral');
});

test('baseline gets sarcasm wrong', () => {
  assert.equal(getBaselineTone('great, another exam tomorrow'), 'positive');
});

test('score turns into the right label at the cutoffs', () => {
  assert.equal(getToneFromScore(0.25), 'positive');
  assert.equal(getToneFromScore(0.24), 'neutral');
  assert.equal(getToneFromScore(-0.25), 'negative');
  assert.equal(getToneFromScore(-0.24), 'neutral');
});

test('confidence is low close to the cutoffs', () => {
  assert.equal(getConfidence(0.25), 'low');
  assert.equal(getConfidence(-0.3), 'low');
  assert.equal(getConfidence(0.8), 'high');
  assert.equal(getConfidence(0), 'high');
});
