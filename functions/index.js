const { onDocumentWritten } = require('firebase-functions/v2/firestore');
const { setGlobalOptions, logger } = require('firebase-functions/v2');
const { initializeApp } = require('firebase-admin/app');
const { getFirestore, Timestamp } = require('firebase-admin/firestore');

const { getBaselineTone, getToneFromScore, getConfidence } = require('./tone');
const { getScore } = require('./language');
const { getWeekStart, getWeekId, makeInsight } = require('./insights');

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

exports.updateInsights = onDocumentWritten('users/{uid}/entries/{entryId}', async (event) => {
  const before = event.data.before.data();
  const after = event.data.after.data();

  if (before && after) {
    const sameMood = before.mood === after.mood;
    const sameTags = JSON.stringify(before.tags) === JSON.stringify(after.tags);
    if (sameMood && sameTags) {
      return;
    }
  }

  const entry = after || before;
  if (!entry.createdAt) {
    return;
  }

  const weekStart = getWeekStart(entry.createdAt.toDate());
  const weekId = getWeekId(entry.createdAt.toDate());

  const from = new Date(weekStart);
  from.setUTCDate(from.getUTCDate() - 1);
  const to = new Date(weekStart);
  to.setUTCDate(to.getUTCDate() + 8);

  const userRef = db.collection('users').doc(event.params.uid);
  const snap = await userRef.collection('entries')
    .where('createdAt', '>=', Timestamp.fromDate(from))
    .where('createdAt', '<', Timestamp.fromDate(to))
    .get();

  const entries = [];
  for (const doc of snap.docs) {
    const data = doc.data();
    if (getWeekId(data.createdAt.toDate()) === weekId) {
      entries.push(data);
    }
  }

  const insight = makeInsight(entries);
  const ref = userRef.collection('insights').doc(weekId);

  if (insight === null) {
    await ref.delete();
    return;
  }

  insight.weekStart = Timestamp.fromDate(weekStart);
  await ref.set(insight);
});
