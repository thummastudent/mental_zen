const { onDocumentWritten } = require('firebase-functions/v2/firestore');
const { onSchedule } = require('firebase-functions/v2/scheduler');
const { setGlobalOptions, logger } = require('firebase-functions/v2');
const { initializeApp } = require('firebase-admin/app');
const { getFirestore, Timestamp } = require('firebase-admin/firestore');
const { getMessaging } = require('firebase-admin/messaging');
const { getRemoteConfig } = require('firebase-admin/remote-config');

const { getBaselineTone, getToneFromScore, getConfidence } = require('./tone');
const { getScore } = require('./language');
const { getWeekStart, getWeekId, makeInsight } = require('./insights');
const { getTimeText } = require('./reminder');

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

exports.sendReminders = onSchedule('every 1 minutes', async () => {
  const time = getTimeText(new Date());
  const snap = await db.collection('users').where('reminderTime', '==', time).get();
  if (snap.empty) {
    return;
  }

  let message = 'Take a minute to write in your journal today.';
  try {
    const template = await getRemoteConfig().getTemplate();
    const param = template.parameters.reminder_text;
    if (param && param.defaultValue && param.defaultValue.value) {
      message = param.defaultValue.value;
    }
  } catch (e) {
    logger.warn('could not load reminder text', { code: e.code || 'unknown' });
  }

  for (const doc of snap.docs) {
    const token = doc.data().fcmToken;
    if (token) {
      try {
        await getMessaging().send({
          token: token,
          notification: { title: 'Mental Zen', body: message },
        });
      } catch (e) {
        logger.warn('reminder not sent', { code: e.code || 'unknown' });
      }
    }
  }
});
