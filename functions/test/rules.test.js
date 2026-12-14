const { test, before, after, beforeEach } = require('node:test');
const fs = require('fs');
const path = require('path');
const {
  initializeTestEnvironment,
  assertFails,
  assertSucceeds,
} = require('@firebase/rules-unit-testing');
const { doc, getDoc, setDoc, updateDoc, deleteDoc } = require('firebase/firestore');

let env;

before(async () => {
  const rules = fs.readFileSync(path.join(__dirname, '../../firestore.rules'), 'utf8');
  env = await initializeTestEnvironment({
    projectId: 'demo-rules-test',
    firestore: { rules: rules, host: '127.0.0.1', port: 8080 },
  });
});

after(async () => {
  await env.cleanup();
});

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (admin) => {
    const db = admin.firestore();
    await setDoc(doc(db, 'users/userA/entries/e1'), {
      text: 'good day',
      mood: 4,
      tags: ['gym'],
      aiTone: 'positive',
      aiScore: 0.8,
      aiConfidence: 'high',
      baselineTone: 'positive',
    });
    await setDoc(doc(db, 'users/userA/insights/week1'), { avgMood: 4 });
  });
});

test('user A can read their own entry', async () => {
  const db = env.authenticatedContext('userA').firestore();
  await assertSucceeds(getDoc(doc(db, 'users/userA/entries/e1')));
});

test('user B can not read or change user A entries', async () => {
  const db = env.authenticatedContext('userB').firestore();
  await assertFails(getDoc(doc(db, 'users/userA/entries/e1')));
  await assertFails(updateDoc(doc(db, 'users/userA/entries/e1'), { text: 'hi' }));
  await assertFails(deleteDoc(doc(db, 'users/userA/entries/e1')));
  await assertFails(getDoc(doc(db, 'users/userA/insights/week1')));
});

test('logged out person can not read anything', async () => {
  const db = env.unauthenticatedContext().firestore();
  await assertFails(getDoc(doc(db, 'users/userA/entries/e1')));
});

test('user can edit an entry after the tone was added', async () => {
  const db = env.authenticatedContext('userA').firestore();
  await assertSucceeds(
    updateDoc(doc(db, 'users/userA/entries/e1'), { text: 'bad day', mood: 2 })
  );
});

test('user can not write the AI fields', async () => {
  const db = env.authenticatedContext('userA').firestore();
  await assertFails(updateDoc(doc(db, 'users/userA/entries/e1'), { aiTone: 'negative' }));
  await assertFails(
    setDoc(doc(db, 'users/userA/entries/e2'), { text: 'hi', mood: 3, aiTone: 'positive' })
  );
});

test('user can delete insights but not make them', async () => {
  const db = env.authenticatedContext('userA').firestore();
  await assertFails(setDoc(doc(db, 'users/userA/insights/week2'), { avgMood: 5 }));
  await assertFails(updateDoc(doc(db, 'users/userA/insights/week1'), { avgMood: 5 }));
  await assertSucceeds(deleteDoc(doc(db, 'users/userA/insights/week1')));
});
