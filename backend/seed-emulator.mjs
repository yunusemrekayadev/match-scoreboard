import { initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';

import { demoMatch, matchId, official, projectId } from './fixtures.mjs';

const authHost = '127.0.0.1:9099';
const databaseHost = '127.0.0.1:9000';
if (process.env.FIREBASE_AUTH_EMULATOR_HOST && process.env.FIREBASE_AUTH_EMULATOR_HOST !== authHost) {
  throw new Error('The seed script only supports a local Auth emulator.');
}

process.env.FIREBASE_AUTH_EMULATOR_HOST = authHost;
const auth = getAuth(initializeApp({
  projectId,
  credential: {
    getAccessToken: async () => ({ access_token: 'owner', expires_in: 3600 }),
  },
}));

try {
  await auth.getUser(official.uid);
} catch (error) {
  if (error.code !== 'auth/user-not-found') throw error;
  await auth.createUser(official);
}

async function send(path, method = 'GET', body) {
  const url = new URL(`http://${databaseHost}/${path}.json`);
  url.searchParams.set('ns', `${projectId}-default-rtdb`);
  const response = await fetch(url, {
    method,
    headers: { Authorization: 'Bearer owner', 'Content-Type': 'application/json' },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  if (!response.ok) throw new Error(`Local RTDB request failed for ${path}: ${response.status} ${await response.text()}`);
  return response.json();
}

const matchPath = `matches/${matchId}`;
if (await send(matchPath) === null) await send(matchPath, 'PUT', demoMatch());
await send(`officials/${matchId}/${official.uid}`, 'PUT', true);
console.log('Seeded a fictional match and official in the local emulators.');
