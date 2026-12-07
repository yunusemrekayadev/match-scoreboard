import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { after, before, beforeEach, test } from 'node:test';

import { assertFails, assertSucceeds, initializeTestEnvironment } from '@firebase/rules-unit-testing';
import { get, onValue, ref, remove, runTransaction, serverTimestamp, set, update } from 'firebase/database';

import { demoMatch, matchId, official, projectId } from './fixtures.mjs';

const matchPath = `matches/${matchId}`;
const statePath = `${matchPath}/state`;
const rolePath = `officials/${matchId}/${official.uid}`;
const otherMatch = 'sunday-league';
let env;

before(async () => {
  env = await initializeTestEnvironment({
    projectId,
    database: { rules: await readFile(new URL('../database.rules.json', import.meta.url), 'utf8') },
  });
});

beforeEach(async () => {
  await env.withSecurityRulesDisabled(async (context) => {
    await set(ref(context.database()), {
      matches: { [matchId]: demoMatch(), [otherMatch]: demoMatch() },
      officials: { [matchId]: { [official.uid]: true } },
    });
  });
});

after(async () => {
  await env?.cleanup();
});

const entry = (db, path = statePath) => ref(db, path);
const officialDb = () => env.authenticatedContext(official.uid).database();
const score = (db, fields = {}) => update(entry(db), {
  homeScore: 2, revision: 1, updatedAt: serverTimestamp(), ...fields,
});

test('a spectator can watch one public board and cannot list matches or write scores', async () => {
  const db = env.unauthenticatedContext().database();
  const snapshot = await assertSucceeds(get(entry(db, matchPath)));
  assert.equal(snapshot.child('state/homeScore').val(), 1);
  await assertFails(get(entry(db, 'matches')));
  await assertFails(get(entry(db, rolePath)));
  await assertFails(score(db));
});

test('only the assigned official can change a match, and only their own assignment is readable', async () => {
  const db = officialDb();
  const role = await assertSucceeds(get(entry(db, rolePath)));
  assert.equal(role.val(), true);
  await assertFails(get(entry(db, `officials/${matchId}`)));
  await assertFails(set(entry(db, `officials/${otherMatch}/${official.uid}`), true));
  await assertFails(update(entry(db, `matches/${otherMatch}/state`), {
    homeScore: 2, revision: 1, updatedAt: serverTimestamp(),
  }));
  await assertFails(score(env.authenticatedContext('unassigned').database()));
  await assertSucceeds(score(db));
});

test('the phase sequence enforces a single scoring action during play', async () => {
  const db = officialDb();
  const state = entry(db);
  const move = (phase, revision, fields = {}) =>
    update(state, { phase, revision, updatedAt: serverTimestamp(), ...fields });
  await assertFails(move('finished', 1));
  await assertFails(move('halfTime', 1, { awayScore: 1 }));
  await assertSucceeds(move('halfTime', 1));
  await assertFails(score(db, { revision: 2 }));
  await assertFails(update(entry(db), { homeScore: 2, updatedAt: serverTimestamp() }));
  await assertFails(update(entry(db), { homeScore: 2, revision: 1 }));
  await assertSucceeds(move('secondHalf', 2));
  await assertFails(score(db, { awayScore: 1, revision: 3 }));
  await assertSucceeds(score(db, { homeScore: 0, revision: 3 }));
  await assertSucceeds(move('finished', 4));
  await assertFails(score(db, { homeScore: 1, revision: 5 }));
});

test('writes reject stale revisions, arbitrary timestamps, metadata, and deletions', async () => {
  const db = officialDb();
  await assertFails(score(db, { revision: 2 }));
  await assertFails(update(entry(db), { homeScore: 2, updatedAt: serverTimestamp() }));
  await assertFails(update(entry(db), { homeScore: 2, revision: 1 }));
  await assertFails(score(db, { updatedAt: 1 }));
  await assertFails(score(db, { homeScore: 1.5 }));
  await assertFails(score(db, { privateNote: 'ignored' }));
  await assertFails(score(db, { homeScore: null }));
  await assertFails(remove(entry(db)));
  await assertFails(set(entry(db, `${matchPath}/home`), 'New name'));
});

test('competing transactions from the same revision commit only one action', async () => {
  function submit(db, key) {
    return runTransaction(entry(db), (current) => {
      if (!current || current.revision !== 0) return;
      return {
        ...current,
        [key]: current[key] + 1,
        revision: 1,
        updatedAt: serverTimestamp(),
      };
    }, { applyLocally: false });
  }
  const first = officialDb();
  const second = officialDb();
  const listeners = [];
  try {
    await Promise.all([first, second].map((db) =>
      new Promise((resolve, reject) => {
        listeners.push(onValue(entry(db), resolve, reject));
      })));
    const outcomes = await Promise.all([submit(first, 'homeScore'), submit(second, 'awayScore')]);
    assert.equal(outcomes.filter((outcome) => outcome.committed).length, 1);
    const state = (await get(entry(first))).val();
    assert.equal(state.revision, 1);
    assert.equal(state.homeScore + state.awayScore, 2);
  } finally {
    listeners.forEach((unsubscribe) => unsubscribe());
  }
});
