import {readFileSync} from 'node:fs';
import {after, before, beforeEach, test} from 'node:test';
import assert from 'node:assert/strict';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  Timestamp,
  collection,
  deleteDoc,
  deleteField,
  doc,
  getDoc,
  getDocs,
  onSnapshot,
  runTransaction,
  serverTimestamp,
  setDoc,
  updateDoc,
  writeBatch,
} from 'firebase/firestore';

let env;

before(async () => {
  env = await initializeTestEnvironment({
    // Not the one of rules.test.js: the files run at the same time.
    projectId: 'demo-whocleans-chores',
    firestore: {rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8')},
  });
});
after(() => env.cleanup());

const db = (uid) => env.authenticatedContext(uid).firestore();
const DAY = 24 * 60 * 60 * 1000;
const due = Timestamp.fromMillis(Date.now() + 60 * 60 * 1000);
const later = Timestamp.fromMillis(due.toMillis() + DAY);

function monday(shift = 0) {
  const now = new Date();
  const day = new Date(now.getTime() - ((now.getUTCDay() + 6) % 7) * DAY + shift * DAY);
  return day.toISOString().slice(0, 10);
}

/** The day of the phone, `shift` days from today. */
const today = (shift = 0) => new Date(Date.now() + shift * DAY).toISOString().slice(0, 10);

/** A chore of a room with neighbours: its points wait for one of them. */
const offered = (uid, changes = {}) => newChore(uid, {points: 0, offer: {points: 3, by: uid}, ...changes});

const newChore = (uid, changes = {}) => ({
  title: 'Помити посуд',
  icon: 'dishes',
  points: 3,
  schedule: {type: 'everyDays', days: 1, deadline: 1260},
  assigneeId: null,
  dueAt: due,
  pausedUntil: null,
  queue: [],
  offset: 0,
  lastDone: null,
  createdBy: uid,
  createdAt: serverTimestamp(),
  ...changes,
});

const chorePath = (d, id = 'c1') => doc(d, 'rooms', 'r1', 'chores', id);
const weekPath = (d, id = monday()) => doc(d, 'rooms', 'r1', 'weeks', id);

// Vlad and Nazar live in the room, Oleh does not.
beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (context) => {
    const d = context.firestore();
    const member = (name) => ({name, pig: 'plain', joinedAt: Timestamp.now()});
    await setDoc(doc(d, 'rooms', 'r1'), {
      name: 'Кімната 214',
      code: 'A7K29Q',
      ownerId: 'vlad',
      members: {vlad: member('vlad'), nazar: member('nazar')},
      createdAt: Timestamp.now(),
    });
    await setDoc(doc(d, 'roomCodes', 'A7K29Q'), {roomId: 'r1'});
    for (const uid of ['vlad', 'nazar']) {
      await setDoc(doc(d, 'users', uid), {name: uid, pig: 'plain', roomId: 'r1'});
    }
    await setDoc(doc(d, 'users', 'oleh'), {name: 'oleh', pig: 'plain', roomId: null});
    await setDoc(chorePath(d), newChore('vlad'));
    await setDoc(chorePath(d, 'once'), newChore('vlad', {schedule: {type: 'once', deadline: 1260}}));
  });
});

/** Marks a chore as done, as the app does; the options break it. */
function complete(uid, {id = 'c1', chore = {}, entry = {}, week = monday(), withWeek = true, withChore = true, removes = false, key} = {}) {
  const d = db(uid);
  const batch = writeBatch(d);
  const name = key ?? `${id}_${due.toMillis()}`;
  if (removes) {
    batch.delete(chorePath(d, id));
  } else if (withChore) {
    batch.update(chorePath(d, id), {
      dueAt: later,
      queue: ['vlad', 'nazar'].filter((it) => it !== uid).concat(uid),
      lastDone: {by: uid, at: serverTimestamp()},
      tally: {day: today(), count: 1},
      ...chore,
    });
  }
  if (withWeek) {
    batch.set(weekPath(d, week), {
      last: name,
      done: {[name]: {choreId: id, title: 'Помити посуд', icon: 'dishes', points: 3, by: uid, at: serverTimestamp(), ...entry}},
    }, {merge: true});
  }
  return batch.commit();
}

test('only those who live here see the chores and the points', async () => {
  await assertSucceeds(getDocs(collection(db('nazar'), 'rooms', 'r1', 'chores')));
  await assertSucceeds(getDoc(weekPath(db('nazar'))));
  await assertFails(getDocs(collection(db('oleh'), 'rooms', 'r1', 'chores')));
  await assertFails(getDoc(chorePath(db('oleh'))));
  await assertFails(getDoc(weekPath(db('oleh'))));
});

test('a neighbour adds, changes and deletes any chore', async () => {
  const d = db('nazar');
  await assertSucceeds(setDoc(chorePath(d, 'c2'), offered('nazar', {assigneeId: 'vlad'})));
  await assertSucceeds(updateDoc(chorePath(d), {title: 'Посуд', points: 1, dueAt: later}));
  await assertSucceeds(deleteDoc(chorePath(d)));
});

const spinOf = (uid, changes = {}) => ({
  spin: {dueAt: due, among: ['vlad', 'nazar'], winner: 'nazar', by: uid, at: serverTimestamp(), ...changes},
});

test('the wheel decides once for each deadline', async () => {
  const d = db('vlad');
  await assertSucceeds(updateDoc(chorePath(d), spinOf('vlad')));
  await assertFails(updateDoc(chorePath(d), spinOf('vlad', {winner: 'vlad'})));
  await assertFails(updateDoc(chorePath(db('nazar')), spinOf('nazar')));
  // Whoever does it, the points and the queue go on as without the wheel.
  await assertSucceeds(complete('nazar'));
  await assertFails(updateDoc(chorePath(d), spinOf('vlad')));
  await assertSucceeds(updateDoc(chorePath(d), spinOf('vlad', {dueAt: later})));
});

test('two spins at the same moment leave one result', async () => {
  const spin = (uid, winner) => {
    const d = db(uid);
    const once = () => runTransaction(d, async (tx) => {
      const {spin} = (await tx.get(chorePath(d))).data();
      if (spin) return spin.winner;
      tx.update(chorePath(d), spinOf(uid, {winner}));
      return winner;
    });
    // The rules see the faster spin before the transaction does, and refuse
    // instead of starting it over. The app tries once more too.
    return once().catch((error) => {
      assert.equal(error.code, 'permission-denied');
      return once();
    });
  };
  const winners = await Promise.all([spin('vlad', 'nazar'), spin('nazar', 'vlad')]);
  assert.equal(winners[0], winners[1]);
  assert.equal((await getDoc(chorePath(db('vlad')))).data().spin.winner, winners[0]);
});

test('spins again when the winner has left', async () => {
  await env.withSecurityRulesDisabled((context) =>
    updateDoc(chorePath(context.firestore()), spinOf('vlad', {winner: 'oleh'})));
  await assertSucceeds(updateDoc(chorePath(db('nazar')), spinOf('nazar')));
});

test('refuses a wrong spin', async () => {
  const d = db('vlad');
  for (const changes of [
    {winner: 'oleh'},
    {among: ['vlad', 'nazar', 'oleh'], winner: 'oleh'},
    {among: ['nazar']},
    {among: ['nazar', 'nazar']},
    {among: ['vlad', 'nazar'], winner: null},
    {by: 'nazar'},
    {dueAt: later},
    {at: Timestamp.fromMillis(0)},
    {extra: 1},
  ]) {
    await assertFails(updateDoc(chorePath(d), spinOf('vlad', changes)));
  }
  await assertFails(updateDoc(chorePath(d), {...spinOf('vlad'), points: 5}));
  await assertFails(updateDoc(chorePath(db('oleh')), spinOf('oleh')));
  await assertFails(setDoc(chorePath(d, 'c2'), offered('vlad', spinOf('vlad'))));
  await updateDoc(chorePath(d), {schedule: {type: 'asNeeded', within: 'day'}, dueAt: null});
  await assertFails(updateDoc(chorePath(d), spinOf('vlad', {dueAt: null})));
});

test('a chore is for the wheel or for one person, not both', async () => {
  const d = db('vlad');
  await assertSucceeds(setDoc(chorePath(d, 'c2'), offered('vlad', {byWheel: true})));
  await assertSucceeds(updateDoc(chorePath(d), {byWheel: true}));
  await assertFails(updateDoc(chorePath(d), {assigneeId: 'nazar'}));
  await assertSucceeds(updateDoc(chorePath(d), {assigneeId: 'nazar', byWheel: false}));
  await assertFails(updateDoc(chorePath(d), {byWheel: 'yes'}));
});

test('a stranger touches nothing', async () => {
  const d = db('oleh');
  await assertFails(setDoc(chorePath(d, 'c2'), offered('oleh')));
  await assertFails(updateDoc(chorePath(d), {points: 1}));
  await assertFails(deleteDoc(chorePath(d)));
  await assertFails(complete('oleh'));
});

test('takes every schedule of the app', async () => {
  const d = db('vlad');
  for (const schedule of [
    {type: 'once', deadline: 0},
    {type: 'everyDays', days: 60, deadline: 1439},
    {type: 'weekdays', days: [1, 3, 5], deadline: 720},
    {type: 'asNeeded', within: 'threeHours'},
  ]) {
    await assertSucceeds(setDoc(chorePath(d, `new-${schedule.type}`), offered('vlad', {schedule})));
  }
});

test('a chore is valid', async () => {
  const d = db('vlad');
  for (const bad of [
    {title: ''},
    {title: 'x'.repeat(41)},
    {icon: 'dragon'},
    {offer: {points: 100, by: 'vlad'}},
    {assigneeId: 'oleh'},
    {createdBy: 'nazar'},
    {queue: ['nazar']},
    {lastDone: {by: 'vlad', at: serverTimestamp()}},
    {extra: true},
    {schedule: {type: 'everyDays', days: 0, deadline: 1260}},
    {schedule: {type: 'everyDays', days: 1, deadline: 1440}},
    {schedule: {type: 'weekdays', days: [], deadline: 1260}},
    {schedule: {type: 'weekdays', days: [8], deadline: 1260}},
    {schedule: {type: 'never', deadline: 1260}},
  ]) {
    await assertFails(setDoc(chorePath(d, 'bad'), offered('vlad', bad)));
  }
  await assertFails(updateDoc(chorePath(d), {points: 2}));
  await assertFails(updateDoc(chorePath(d), {createdBy: 'nazar'}));
});

test('done: the points and the turn go in one write', async () => {
  await assertSucceeds(complete('nazar'));
  const week = (await getDoc(weekPath(db('vlad')))).data();
  assert.deepEqual(Object.values(week.done).map((it) => [it.by, it.points]), [['nazar', 3]]);
});

test('the entries of others stay when one is added', async () => {
  await complete('nazar');
  await assertSucceeds(complete('vlad', {id: 'once', removes: true}));
  assert.equal(Object.keys((await getDoc(weekPath(db('vlad')))).data().done).length, 2);
});

test('no points without the chore, for another or of another size', async () => {
  await assertFails(complete('nazar', {withChore: false}));
  await assertFails(complete('nazar', {entry: {points: 5}}));
  await assertFails(complete('nazar', {entry: {by: 'vlad'}}));
  await assertFails(complete('nazar', {entry: {title: 'Інше'}}));
  await assertFails(complete('nazar', {chore: {lastDone: {by: 'vlad', at: serverTimestamp()}}}));
  await assertFails(complete('nazar', {chore: {queue: ['oleh']}}));
  await assertFails(complete('nazar', {key: 'c1_1'}));
  // Only a chore that comes once goes when it is done.
  await assertFails(complete('nazar', {removes: true}));
});

test('points go to this week only, and stay', async () => {
  await assertFails(complete('nazar', {week: monday(-14)}));
  await assertFails(complete('nazar', {week: monday(14)}));
  await assertFails(complete('nazar', {week: monday(1)}));
  await assertFails(complete('nazar', {week: 'now'}));
  await complete('nazar');
  const key = `c1_${due.toMillis()}`;
  await assertFails(updateDoc(weekPath(db('vlad')), {[`done.${key}`]: deleteField()}));
  await assertFails(updateDoc(weekPath(db('vlad')), {[`done.${key}.points`]: 5}));
  await assertFails(deleteDoc(weekPath(db('vlad'))));
});

test('the same time does not count twice', async () => {
  await complete('nazar');
  await assertFails(complete('vlad'));
  // Not even with the deadline moved back.
  await updateDoc(chorePath(db('vlad')), {dueAt: due});
  await assertFails(complete('vlad'));
});

test('two at once: one gets the points, the other learns about it', async () => {
  const mark = (uid) => {
    const d = db(uid);
    return runTransaction(d, async (tx) => {
      const chore = (await tx.get(chorePath(d))).data();
      if (!chore.dueAt.isEqual(due)) throw new Error('already done');
      const key = `c1_${due.toMillis()}`;
      tx.update(chorePath(d), {dueAt: later, queue: [uid], lastDone: {by: uid, at: serverTimestamp()}, tally: {day: today(), count: 1}});
      tx.set(weekPath(d), {
        last: key,
        done: {[key]: {choreId: 'c1', title: chore.title, icon: chore.icon, points: chore.points, by: uid, at: serverTimestamp()}},
      }, {merge: true});
    });
  };
  const results = await Promise.allSettled([mark('vlad'), mark('nazar')]);
  assert.deepEqual(results.map((it) => it.status).sort(), ['fulfilled', 'rejected']);
  assert.equal(Object.keys((await getDoc(weekPath(db('vlad')))).data().done).length, 1);
});

test('the points of a chore need a neighbour', async () => {
  const [vlad, nazar] = [db('vlad'), db('nazar')];
  // Not by oneself, and not in the name of another.
  for (const bad of [
    newChore('vlad'),
    offered('vlad', {points: 1}),
    offered('vlad', {offer: null}),
    offered('vlad', {offer: {points: 3, by: 'nazar'}}),
    offered('vlad', {offer: {points: 4, by: 'vlad'}}),
    offered('vlad', {offer: {points: 3, by: 'vlad', extra: 1}}),
  ]) {
    await assertFails(setDoc(chorePath(vlad, 'c2'), bad));
  }
  await assertSucceeds(setDoc(chorePath(vlad, 'c2'), offered('vlad')));
  await assertFails(updateDoc(chorePath(vlad, 'c2'), {points: 3, offer: null}));
  await assertFails(updateDoc(chorePath(vlad, 'c2'), {points: 1, offer: null}));
  await assertFails(updateDoc(chorePath(nazar, 'c2'), {points: 5, offer: null}));
  await assertFails(updateDoc(chorePath(nazar, 'c2'), {points: 3}));
  await assertSucceeds(updateDoc(chorePath(nazar, 'c2'), {points: 3, offer: null}));

  // More is an offer again, fewer is not.
  await assertFails(updateDoc(chorePath(vlad, 'c2'), {points: 5}));
  await assertFails(updateDoc(chorePath(vlad, 'c2'), {offer: {points: 1, by: 'vlad'}}));
  await assertSucceeds(updateDoc(chorePath(vlad, 'c2'), {title: 'Вікна', offer: {points: 5, by: 'vlad'}}));
  await assertSucceeds(updateDoc(chorePath(nazar, 'c2'), {offer: null}));
  assert.equal((await getDoc(chorePath(vlad, 'c2'))).data().points, 3);
  await assertSucceeds(updateDoc(chorePath(vlad, 'c2'), {points: 1}));
});

test('the points nobody agreed to do not count', async () => {
  await setDoc(chorePath(db('vlad'), 'c2'), offered('vlad'));
  await assertFails(complete('vlad', {id: 'c2'}));
  await assertSucceeds(complete('vlad', {id: 'c2', entry: {points: 0}}));
});

test('alone in the room there is nobody to ask', async () => {
  await env.withSecurityRulesDisabled((context) =>
    updateDoc(doc(context.firestore(), 'rooms', 'r1'), {'members.nazar': deleteField()}));
  const d = db('vlad');
  await assertSucceeds(setDoc(chorePath(d, 'c2'), newChore('vlad')));
  await assertFails(setDoc(chorePath(d, 'c3'), offered('vlad')));
  await assertSucceeds(updateDoc(chorePath(d), {points: 5}));
});

test('moving the time does not make more points', async () => {
  const d = db('vlad');
  const again = (count, points, schedule = {type: 'everyDays', days: 1, deadline: 1260}, day = today()) => {
    const due = Timestamp.fromMillis(later.toMillis() + count * 1000);
    return updateDoc(chorePath(d), {schedule, dueAt: due}).then(() => {
      const batch = writeBatch(d);
      const key = `c1_${due.toMillis()}`;
      batch.update(chorePath(d), {dueAt: later, queue: [], lastDone: {by: 'vlad', at: serverTimestamp()}, tally: {day, count}});
      batch.set(weekPath(d), {last: key, done: {[key]: {choreId: 'c1', title: 'Помити посуд', icon: 'dishes', points, by: 'vlad', at: serverTimestamp()}}}, {merge: true});
      return batch.commit();
    });
  };
  await assertSucceeds(complete('vlad'));
  await assertFails(again(2, 3));
  // Neither does another day or count.
  await assertFails(again(1, 3));
  await assertFails(again(1, 3, undefined, today(-1)));
  await assertFails(again(1, 3, undefined, today(3)));
  await assertSucceeds(again(2, 0));
  // A chore «as needed» comes up more often, but not without an end.
  const asNeeded = {type: 'asNeeded', within: 'day'};
  await assertSucceeds(again(3, 3, asNeeded));
  await assertFails(again(4, 3, asNeeded));
  await assertSucceeds(again(4, 0, asNeeded));
  // Turned into a chore for one time it goes when it is done.
  await updateDoc(chorePath(d), {schedule: {type: 'once', deadline: 1260}, dueAt: due});
  await assertFails(complete('vlad', {removes: true, key: `c1_${due.toMillis()}`}));
});

test('after a spin the time stays', async () => {
  const d = db('nazar');
  await updateDoc(chorePath(d), spinOf('nazar'));
  await assertFails(updateDoc(chorePath(d), {dueAt: later}));
  await assertFails(updateDoc(chorePath(d), {schedule: {type: 'once', deadline: 1260}}));
  await assertFails(updateDoc(chorePath(d), {pausedUntil: later, dueAt: later}));
  await assertSucceeds(updateDoc(chorePath(d), {title: 'Посуд'}));
});

const KEY = `c1_${due.toMillis()}`;
const inEntry = (uid, changes) => updateDoc(weekPath(db(uid)), {
  last: KEY,
  ...Object.fromEntries(Object.entries(changes).map(([field, value]) => [`done.${KEY}.${field}`, value])),
});
const objection = (uid, changes = {}) => ({
  objection: {by: uid, at: serverTimestamp(), text: 'Там досі пил', votes: {[uid]: false}, ...changes},
});
/** Moves the time of the entry, or of its objection, back by `hours`. */
const longAgo = (field, hours) => env.withSecurityRulesDisabled((context) =>
  updateDoc(weekPath(context.firestore()), {[`done.${KEY}.${field}`]: Timestamp.fromMillis(Date.now() - hours * 60 * 60 * 1000)}));

const swapOf = (from, to, changes = {}) => ({
  swap: {dueAt: due, from, to, inReturn: null, status: 'asked', ...changes},
});

/** Nazar says yes to Vlad: `c1` for `c2`; the options break it. */
function swapBoth({c1 = {'swap.status': 'agreed'}, c2 = {}, withOther = true} = {}) {
  const d = db('nazar');
  const batch = writeBatch(d);
  batch.update(chorePath(d), c1);
  if (withOther) {
    batch.update(chorePath(d, 'c2'), swapOf('nazar', 'vlad', {
      dueAt: later, inReturn: {choreId: 'c1', dueAt: due}, status: 'agreed', ...c2,
    }));
  }
  return batch.commit();
}

/** Vlad wants to do `c2` of Nazar for it. */
async function askForReturn() {
  await env.withSecurityRulesDisabled((context) =>
    setDoc(chorePath(context.firestore(), 'c2'), newChore('nazar', {dueAt: later})));
  await updateDoc(chorePath(db('vlad')), swapOf('vlad', 'nazar', {inReturn: {choreId: 'c2', dueAt: later}}));
}

test('a neighbour is asked to do a chore, and only they answer', async () => {
  const [vlad, nazar] = [db('vlad'), db('nazar')];
  await assertSucceeds(updateDoc(chorePath(vlad), swapOf('vlad', 'nazar')));
  await assertFails(updateDoc(chorePath(vlad), {'swap.status': 'agreed'}));
  await assertFails(updateDoc(chorePath(nazar), {'swap.status': 'agreed', points: 5}));
  await assertFails(updateDoc(chorePath(nazar), {'swap.status': 'agreed', 'swap.to': 'vlad'}));
  await assertFails(updateDoc(chorePath(nazar), {swap: null}));
  await assertSucceeds(updateDoc(chorePath(nazar), {'swap.status': 'refused'}));
  // Another try, taken back, and one more.
  await assertSucceeds(updateDoc(chorePath(vlad), swapOf('vlad', 'nazar')));
  await assertSucceeds(updateDoc(chorePath(vlad), {swap: null}));
  await assertSucceeds(updateDoc(chorePath(vlad), swapOf('vlad', 'nazar')));
  await assertSucceeds(updateDoc(chorePath(nazar), {'swap.status': 'agreed'}));
});

test('what was agreed stays until the chore is done', async () => {
  const [vlad, nazar] = [db('vlad'), db('nazar')];
  await updateDoc(chorePath(vlad), swapOf('vlad', 'nazar'));
  await updateDoc(chorePath(nazar), {'swap.status': 'agreed'});
  await assertFails(updateDoc(chorePath(vlad), {swap: null}));
  await assertFails(updateDoc(chorePath(nazar), {'swap.status': 'refused'}));
  await assertFails(updateDoc(chorePath(nazar), swapOf('nazar', 'vlad')));
  await assertFails(updateDoc(chorePath(vlad), spinOf('vlad')));
  await assertFails(updateDoc(chorePath(vlad), {dueAt: later}));
  await assertSucceeds(updateDoc(chorePath(vlad), {title: 'Посуд'}));
  await assertSucceeds(updateDoc(chorePath(vlad), {title: 'Помити посуд'}));
  await assertSucceeds(complete('nazar'));
  await assertSucceeds(updateDoc(chorePath(vlad), swapOf('vlad', 'nazar', {dueAt: later})));
});

test('refuses a wrong question about a swap', async () => {
  const d = db('vlad');
  for (const changes of [
    {from: 'nazar'},
    {to: 'vlad'},
    {to: 'oleh'},
    {dueAt: later},
    {status: 'agreed'},
    {status: 'refused'},
    {inReturn: {choreId: 'c1', dueAt: due}},
    {inReturn: {choreId: 'c2'}},
    {inReturn: 'beer'},
    {extra: 1},
  ]) {
    await assertFails(updateDoc(chorePath(d), swapOf('vlad', 'nazar', changes)));
  }
  await assertFails(updateDoc(chorePath(d), {...swapOf('vlad', 'nazar'), points: 1}));
  await assertFails(updateDoc(chorePath(db('oleh')), swapOf('oleh', 'nazar')));
  const past = Timestamp.fromMillis(Date.now() - 1000);
  await env.withSecurityRulesDisabled((context) => updateDoc(chorePath(context.firestore()), {dueAt: past}));
  await assertFails(updateDoc(chorePath(d), swapOf('vlad', 'nazar', {dueAt: past})));
});

test('after the deadline nobody says yes', async () => {
  const past = Timestamp.fromMillis(Date.now() - 1000);
  await env.withSecurityRulesDisabled((context) =>
    updateDoc(chorePath(context.firestore()), {dueAt: past, ...swapOf('vlad', 'nazar', {dueAt: past})}));
  await assertFails(updateDoc(chorePath(db('nazar')), {'swap.status': 'agreed'}));
});

test('two chores change hands in one write', async () => {
  await askForReturn();
  await assertFails(swapBoth({withOther: false}));
  await assertFails(swapBoth({c1: {'swap.status': 'refused'}}));
  await assertFails(swapBoth({c2: {to: 'nazar'}}));
  await assertFails(swapBoth({c2: {from: 'vlad', to: 'nazar'}}));
  await assertFails(swapBoth({c2: {dueAt: due}}));
  await assertFails(swapBoth({c2: {status: 'asked'}}));
  await assertFails(swapBoth({c2: {inReturn: null}}));
  await assertFails(updateDoc(chorePath(db('vlad'), 'c2'), swapOf('nazar', 'vlad', {
    dueAt: later, inReturn: {choreId: 'c1', dueAt: due}, status: 'agreed',
  })));
  await assertSucceeds(swapBoth());
});

test('a swap needs the other chore as it was', async () => {
  await askForReturn();
  await env.withSecurityRulesDisabled((context) =>
    updateDoc(chorePath(context.firestore(), 'c2'), {dueAt: Timestamp.fromMillis(later.toMillis() + DAY)}));
  await assertFails(swapBoth());
  await assertSucceeds(updateDoc(chorePath(db('nazar')), {'swap.status': 'refused'}));
});

test('a neighbour objects within three hours, once', async () => {
  await complete('nazar');
  await assertFails(inEntry('nazar', objection('nazar')));
  await assertFails(inEntry('oleh', objection('oleh')));
  for (const bad of [
    {by: 'nazar'},
    {at: Timestamp.fromMillis(0)},
    {text: 'x'.repeat(101)},
    {votes: {vlad: false, oleh: false}},
    {votes: {nazar: false}},
    {extra: 1},
  ]) {
    await assertFails(inEntry('vlad', objection('vlad', bad)));
  }
  await assertFails(inEntry('vlad', {...objection('vlad'), points: 0}));
  await longAgo('at', 4);
  await assertFails(inEntry('vlad', objection('vlad')));
  await longAgo('at', 2);
  await assertSucceeds(inEntry('vlad', objection('vlad')));
  await assertFails(inEntry('vlad', objection('vlad')));
});

test('everybody votes for themselves, within three hours', async () => {
  await complete('nazar');
  await assertFails(inEntry('vlad', {'objection.votes.vlad': true}));
  await inEntry('vlad', objection('vlad'));
  await assertFails(inEntry('oleh', {'objection.votes.oleh': true}));
  await assertFails(inEntry('vlad', {'objection.votes.nazar': false}));
  await assertFails(inEntry('nazar', {'objection.votes.nazar': 'yes'}));
  await assertFails(inEntry('nazar', {'objection.votes.nazar': false}));
  await assertFails(inEntry('nazar', {'objection.text': ''}));
  await assertSucceeds(inEntry('nazar', {'objection.votes.nazar': true}));
  // Changed their mind.
  await assertSucceeds(inEntry('vlad', {'objection.votes.vlad': true}));
  await longAgo('objection.at', 4);
  await assertFails(inEntry('vlad', {'objection.votes.vlad': false}));
});

test('who did it does it again, and may hear another objection', async () => {
  await complete('nazar');
  const again = {objection: deleteField(), at: serverTimestamp()};
  await assertFails(inEntry('nazar', again));
  await inEntry('vlad', objection('vlad'));
  await assertFails(inEntry('vlad', again));
  await assertFails(inEntry('nazar', {objection: deleteField()}));
  await assertFails(inEntry('nazar', {...again, points: 5}));
  await assertSucceeds(inEntry('nazar', again));
  await assertSucceeds(inEntry('vlad', objection('vlad')));
});

test('a room is created with twenty chores in one write', async () => {
  const d = db('oleh');
  const batch = writeBatch(d);
  batch.set(doc(d, 'rooms', 'r2'), {
    name: 'Квартира',
    code: 'B7K29Q',
    ownerId: 'oleh',
    members: {oleh: {name: 'oleh', pig: 'plain', joinedAt: serverTimestamp()}},
    createdAt: serverTimestamp(),
  });
  batch.set(doc(d, 'roomCodes', 'B7K29Q'), {roomId: 'r2'});
  batch.update(doc(d, 'users', 'oleh'), {roomId: 'r2'});
  for (let i = 0; i < 20; i++) {
    batch.set(doc(d, 'rooms', 'r2', 'chores', `c${i}`), newChore('oleh', {offset: i, schedule: {type: 'weekdays', days: [1, 2, 3], deadline: 1260}}));
  }
  await assertSucceeds(batch.commit());
});

test('the last one out takes the chores and the weeks along', async () => {
  await complete('nazar');
  const nazar = db('nazar');
  const leave = writeBatch(nazar);
  leave.update(doc(nazar, 'rooms', 'r1'), {'members.nazar': deleteField()});
  leave.update(doc(nazar, 'users', 'nazar'), {roomId: null});
  await assertSucceeds(leave.commit());
  await assertFails(getDoc(chorePath(nazar)));

  const d = db('vlad');
  const batch = writeBatch(d);
  batch.delete(chorePath(d));
  batch.delete(chorePath(d, 'once'));
  batch.delete(weekPath(d));
  batch.delete(doc(d, 'rooms', 'r1'));
  batch.delete(doc(d, 'roomCodes', 'A7K29Q'));
  batch.update(doc(d, 'users', 'vlad'), {roomId: null});
  await assertSucceeds(batch.commit());
});

// A rule that fails with an error instead of a refusal stops the other
// listeners too, and the app stays in a room that is gone.
test('the last one out hears about it while listening to the chores', async () => {
  await complete('nazar');
  const d = db('vlad');
  await env.withSecurityRulesDisabled((context) =>
    updateDoc(doc(context.firestore(), 'rooms', 'r1'), {'members.nazar': deleteField()}));
  let left;
  const heard = new Promise((resolve) => (left = resolve));
  const ready = [];
  const listen = (ref, onNext = () => {}) => ready.push(new Promise((resolve) =>
    onSnapshot(ref, (snapshot) => { resolve(); onNext(snapshot); }, () => {})));
  listen(collection(d, 'rooms', 'r1', 'chores'));
  listen(weekPath(d));
  listen(doc(d, 'rooms', 'r1'));
  listen(doc(d, 'users', 'vlad'), (user) => {
    if (!user.metadata.hasPendingWrites && user.data().roomId === null) left(true);
  });
  await Promise.all(ready);

  await runTransaction(d, async (tx) => {
    await tx.get(doc(d, 'rooms', 'r1'));
    tx.delete(chorePath(d));
    tx.delete(chorePath(d, 'once'));
    tx.delete(weekPath(d));
    tx.delete(doc(d, 'rooms', 'r1'));
    tx.delete(doc(d, 'roomCodes', 'A7K29Q'));
    tx.update(doc(d, 'users', 'vlad'), {roomId: null});
  });
  assert.ok(await Promise.race([
    heard,
    new Promise((resolve) => setTimeout(() => resolve(false), 5000)),
  ]));
});
