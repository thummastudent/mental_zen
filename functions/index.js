const { onDocumentWritten } = require('firebase-functions/v2/firestore');
const { setGlobalOptions, logger } = require('firebase-functions/v2');
const { initializeApp } = require('firebase-admin/app');
const { getFirestore } = require('firebase-admin/firestore');

const { getBaselineTone, getToneFromScore, getConfidence } = require('./tone');
const { getScore } = require('./language');

initializeApp();
setGlobalOptions({ maxInstances: 5 });

const db = getFirestore();

exports.checkTone = onDocumentWritten('users/{uid}/entries/{entryId}', async (event) => {
  const before = event.data.before.data();
  const after = event.data.after.data();

  if (!after) {
    return;
  }
  if (before && before.text === after.text) {
    return;
  }

  const text = after.text || '';
  const result = {
    aiTone: null,
    aiScore: null,
    aiConfidence: 'not sure',
    baselineTone: getBaselineTone(text),
  };

  try {
    const score = await getScore(text);
    result.aiTone = getToneFromScore(score);
    result.aiScore = score;
    result.aiConfidence = getConfidence(score);
  } catch (e) {
    logger.warn('tone api failed, using baseline', { code: e.code || 'unknown' });
  }

  const ref = event.data.after.ref;
  const latest = await ref.get();
  if (!latest.exists || latest.data().text !== text) {
    return;
  }
  await ref.update(result);
});
