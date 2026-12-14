const { test } = require('node:test');
const assert = require('node:assert');
const { getTimeText } = require('../reminder');

test('time matches how the app saves the reminder time', () => {
  assert.equal(getTimeText(new Date('2026-12-14T01:00:00Z')), '20:00');
  assert.equal(getTimeText(new Date('2026-12-13T14:05:00Z')), '09:05');
  assert.equal(getTimeText(new Date('2026-12-14T05:00:00Z')), '00:00');
});
