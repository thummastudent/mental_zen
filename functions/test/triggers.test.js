const { test, before, after } = require('node:test');
const assert = require('node:assert');
const { initializeApp, deleteApp } = require('firebase-admin/app');
const { getFirestore, Timestamp } = require('firebase-admin/firestore');
const { getWeekId } = require('../insights');

const uid = 'tester' + Date.now();
let app;
let user;

before(() => {
  app = initializeApp({ projectId: 'demo-mental-zen' });
  user = getFirestore(app).collection('users').doc(uid);
});

after(async () => {
  await deleteApp(app);
});

async function waitFor(check) {
  let tries = 0;
  while (tries < 60) {
    const result = await check();
    if (result) {
      return result;
    }
    await new Promise((done) => setTimeout(done, 500));
    tries = tries + 1;
  }
  throw new Error('waited too long');
}

test('saved entry gets the baseline when the API is not reachable', async () => {
  const ref = user.collection('entries').doc('e1');
  await ref.set({ text: 'had a great day', mood: 5, tags: ['gym'], createdAt: Timestamp.now() });

  const data = await waitFor(async () => {
    const doc = await ref.get();
    return doc.data().baselineTone ? doc.data() : null;
  });
  assert.equal(data.baselineTone, 'positive');
  assert.equal(data.aiTone, null);
  assert.equal(data.aiConfidence, 'not sure');
});

test('editing the text runs the tone check again', async () => {
  const ref = user.collection('entries').doc('e1');
  await ref.update({ text: 'had a terrible day' });

  await waitFor(async () => {
    const doc = await ref.get();
    return doc.data().baselineTone === 'negative';
  });
});

test('insight shows up at 3 entries and goes away under 3', async () => {
  const now = Timestamp.now();
  const ref = user.collection('insights').doc(getWeekId(now.toDate()));

  await user.collection('entries').doc('e2').set({ text: 'class', mood: 2, tags: ['school'], createdAt: now });
  await new Promise((done) => setTimeout(done, 3000));
  assert.equal((await ref.get()).exists, false);

  await user.collection('entries').doc('e3').set({ text: 'lifted', mood: 5, tags: ['gym'], createdAt: now });
  const doc = await waitFor(async () => {
    const snap = await ref.get();
    return snap.exists ? snap : null;
  });
  assert.equal(doc.data().avgMood, 4);
  assert.equal(doc.data().topTags[0], 'gym');

  await user.collection('entries').doc('e3').delete();
  await waitFor(async () => {
    const snap = await ref.get();
    return !snap.exists;
  });
});

test('deleting all the data at once does not bring the insight back', async () => {
  const now = Timestamp.now();
  const entries = user.collection('entries');
  const ref = user.collection('insights').doc(getWeekId(now.toDate()));

  await entries.doc('d1').set({ text: 'one', mood: 3, tags: [], createdAt: now });
  await entries.doc('d2').set({ text: 'two', mood: 3, tags: [], createdAt: now });
  await entries.doc('d3').set({ text: 'three', mood: 3, tags: [], createdAt: now });
  await waitFor(async () => (await ref.get()).exists);

  const all = await entries.get();
  const batch = getFirestore(app).batch();
  for (const doc of all.docs) {
    batch.delete(doc.ref);
  }
  batch.delete(ref);
  batch.delete(user);
  await batch.commit();

  await new Promise((done) => setTimeout(done, 5000));
  assert.equal((await ref.get()).exists, false);
  assert.equal((await entries.get()).size, 0);
});
