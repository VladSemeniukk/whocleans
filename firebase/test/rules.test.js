import {readFileSync} from 'node:fs';
import {after, before, beforeEach, test} from 'node:test';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  collection,
  deleteField,
  doc,
  getDoc,
  getDocs,
  serverTimestamp,
  setDoc,
  updateDoc,
  writeBatch,
} from 'firebase/firestore';

let env;
const CODE = 'A7K29Q';

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-whocleans',
    firestore: {rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8')},
  });
});
after(() => env.cleanup());
beforeEach(() => env.clearFirestore());

const db = (uid) => env.authenticatedContext(uid).firestore();
const me = (uid) => ({name: uid, pig: 'plain'});
const entry = (uid) => ({...me(uid), joinedAt: serverTimestamp()});
const register = (uid) => setDoc(doc(db(uid), 'users', uid), {...me(uid), roomId: null});

function create(uid, {room = {}, code = CODE, codeData = {roomId: 'r1'}, user = {roomId: 'r1'}} = {}) {
  const d = db(uid);
  const batch = writeBatch(d);
  batch.set(doc(d, 'rooms', 'r1'), {
    name: 'Кімната 214',
    code,
    ownerId: uid,
    members: {[uid]: entry(uid)},
    createdAt: serverTimestamp(),
    ...room,
  });
  if (codeData) batch.set(doc(d, 'roomCodes', code), codeData);
  if (user) batch.update(doc(d, 'users', uid), user);
  return batch.commit();
}

function join(uid, {member = entry(uid), room = {}, user = {roomId: 'r1'}} = {}) {
  const d = db(uid);
  const batch = writeBatch(d);
  batch.update(doc(d, 'rooms', 'r1'), {[`members.${uid}`]: member, ...room});
  if (user) batch.update(doc(d, 'users', uid), user);
  return batch.commit();
}

function leave(uid, {removes = uid, room = {}, user = {roomId: null}} = {}) {
  const d = db(uid);
  const batch = writeBatch(d);
  batch.update(doc(d, 'rooms', 'r1'), {[`members.${removes}`]: deleteField(), ...room});
  if (user) batch.update(doc(d, 'users', uid), user);
  return batch.commit();
}

async function roomOf(...uids) {
  for (const uid of uids) await register(uid);
  await create(uids[0]);
  for (const uid of uids.slice(1)) await join(uid);
}

test('a stranger without an account reads nothing', async () => {
  await roomOf('vlad');
  const d = env.unauthenticatedContext().firestore();
  await assertFails(getDoc(doc(d, 'rooms', 'r1')));
  await assertFails(getDoc(doc(d, 'roomCodes', CODE)));
  await assertFails(getDoc(doc(d, 'users', 'vlad')));
});

test('a profile is private and valid', async () => {
  await assertSucceeds(register('vlad'));
  await assertSucceeds(getDoc(doc(db('vlad'), 'users', 'vlad')));
  await assertFails(getDoc(doc(db('nazar'), 'users', 'vlad')));
  await assertFails(setDoc(doc(db('nazar'), 'users', 'vlad'), {...me('x'), roomId: null}));
  for (const bad of [{name: ''}, {name: ' x'}, {name: 'x'.repeat(21)}, {pig: 'dragon'}, {admin: true}, {roomId: 'r1'}]) {
    await assertFails(setDoc(doc(db('oleh'), 'users', 'oleh'), {...me('oleh'), roomId: null, ...bad}));
  }
});

test('creates a room together with its code', async () => {
  await register('vlad');
  await assertSucceeds(create('vlad'));
});

test('a room is created only whole and only for oneself', async () => {
  await register('vlad');
  await assertFails(create('vlad', {codeData: null}));
  await assertFails(create('vlad', {user: null}));
  await assertFails(create('vlad', {codeData: {roomId: 'other'}}));
  await assertFails(create('vlad', {code: 'A7K290'}));
  await assertFails(create('vlad', {room: {ownerId: 'nazar'}}));
  await assertFails(create('vlad', {room: {name: ''}}));
  await assertFails(create('vlad', {room: {members: {vlad: entry('vlad'), nazar: entry('nazar')}}}));
  await assertFails(create('vlad', {room: {members: {vlad: {...entry('vlad'), name: 'Hacker'}}}}));
});

test('a taken code cannot be taken over', async () => {
  await roomOf('vlad');
  await register('nazar');
  const d = db('nazar');
  const batch = writeBatch(d);
  batch.set(doc(d, 'rooms', 'r2'), {name: 'x', code: CODE, ownerId: 'nazar', members: {nazar: entry('nazar')}, createdAt: serverTimestamp()});
  batch.set(doc(d, 'roomCodes', CODE), {roomId: 'r2'});
  batch.update(doc(d, 'users', 'nazar'), {roomId: 'r2'});
  await assertFails(batch.commit());
});

test('a code opens the room, but codes and rooms cannot be listed', async () => {
  await roomOf('vlad');
  await assertSucceeds(getDoc(doc(db('nazar'), 'roomCodes', CODE)));
  await assertSucceeds(getDoc(doc(db('nazar'), 'rooms', 'r1')));
  await assertFails(getDocs(collection(db('nazar'), 'roomCodes')));
  await assertFails(getDocs(collection(db('vlad'), 'rooms')));
});

test('joins a room', async () => {
  await roomOf('vlad');
  await register('nazar');
  await assertSucceeds(join('nazar'));
});

test('joining changes nothing else', async () => {
  await roomOf('vlad');
  await register('nazar');
  await assertFails(join('nazar', {user: null}));
  await assertFails(join('nazar', {member: {...entry('nazar'), name: 'Влад'}}));
  await assertFails(join('nazar', {member: {...entry('nazar'), points: 100}}));
  await assertFails(join('nazar', {room: {ownerId: 'nazar'}}));
  await assertFails(join('nazar', {room: {name: 'Моя'}}));
  await assertFails(join('nazar', {room: {'members.oleh': entry('oleh')}}));
  await assertFails(join('nazar', {room: {'members.vlad': deleteField()}}));
});

test('a room holds 12 people', async () => {
  const uids = Array.from({length: 13}, (_, i) => `user${i}`);
  await roomOf(...uids.slice(0, 12));
  await register(uids[12]);
  await assertFails(join(uids[12]));
});

test('nobody is in two rooms', async () => {
  await roomOf('vlad', 'nazar');
  const d = db('nazar');
  const batch = writeBatch(d);
  batch.set(doc(d, 'rooms', 'r2'), {name: 'x', code: 'B7K29Q', ownerId: 'nazar', members: {nazar: entry('nazar')}, createdAt: serverTimestamp()});
  batch.set(doc(d, 'roomCodes', 'B7K29Q'), {roomId: 'r2'});
  batch.update(doc(d, 'users', 'nazar'), {roomId: 'r2'});
  await assertFails(batch.commit());
});

test('leaves a room, but cannot remove a neighbour', async () => {
  await roomOf('vlad', 'nazar', 'oleh');
  await assertFails(leave('nazar', {removes: 'oleh'}));
  await assertFails(leave('nazar', {user: null}));
  await assertFails(leave('nazar', {room: {ownerId: 'nazar'}}));
  await assertFails(leave('nazar', {room: {ownerId: 'oleh'}}));
  await assertSucceeds(leave('nazar'));
});

test('the profile alone cannot leave or enter a room', async () => {
  await roomOf('vlad');
  await assertFails(updateDoc(doc(db('vlad'), 'users', 'vlad'), {roomId: null}));
  await register('nazar');
  await assertFails(updateDoc(doc(db('nazar'), 'users', 'nazar'), {roomId: 'r1'}));
});

test('the owner hands the room over when leaving', async () => {
  await roomOf('vlad', 'nazar');
  await assertFails(leave('vlad'));
  await assertFails(leave('vlad', {room: {ownerId: 'stranger'}}));
  await assertSucceeds(leave('vlad', {room: {ownerId: 'nazar'}}));
});

test('the last one deletes the room with its code', async () => {
  await roomOf('vlad', 'nazar');
  const remove = (uid, {code = true} = {}) => {
    const d = db(uid);
    const batch = writeBatch(d);
    batch.delete(doc(d, 'rooms', 'r1'));
    if (code) batch.delete(doc(d, 'roomCodes', CODE));
    batch.update(doc(d, 'users', uid), {roomId: null});
    return batch.commit();
  };
  await assertFails(remove('nazar'));
  await leave('nazar');
  await assertFails(remove('vlad', {code: false}));
  await assertSucceeds(remove('vlad'));
});

test('a stranger cannot change a room', async () => {
  await roomOf('vlad');
  await register('nazar');
  await assertFails(updateDoc(doc(db('nazar'), 'rooms', 'r1'), {name: 'x'}));
  await assertFails(updateDoc(doc(db('nazar'), 'rooms', 'r1'), {'members.vlad.name': 'x'}));
});
