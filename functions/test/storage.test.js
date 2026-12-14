const { test, before, after } = require('node:test');
const fs = require('fs');
const path = require('path');
const {
  initializeTestEnvironment,
  assertFails,
  assertSucceeds,
} = require('@firebase/rules-unit-testing');
const { ref, uploadBytes, getBytes } = require('firebase/storage');

const photo = 'users/userA/entries/photo.jpg';
let env;

before(async () => {
  const rules = fs.readFileSync(path.join(__dirname, '../../storage.rules'), 'utf8');
  env = await initializeTestEnvironment({
    projectId: 'demo-mental-zen',
    storage: { rules: rules, host: '127.0.0.1', port: 9199 },
  });
});

after(async () => {
  await env.cleanup();
});

test('user A can upload and see their own photo', async () => {
  const storage = env.authenticatedContext('userA').storage();
  await assertSucceeds(uploadBytes(ref(storage, photo), new Uint8Array([1, 2, 3])));
  await assertSucceeds(getBytes(ref(storage, photo)));
});

test('user B can not see or replace user A photo', async () => {
  const storage = env.authenticatedContext('userB').storage();
  await assertFails(getBytes(ref(storage, photo)));
  await assertFails(uploadBytes(ref(storage, photo), new Uint8Array([9])));
});

test('logged out person can not see photos', async () => {
  const storage = env.unauthenticatedContext().storage();
  await assertFails(getBytes(ref(storage, photo)));
});
