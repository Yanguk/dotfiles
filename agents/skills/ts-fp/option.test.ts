import assert from 'node:assert/strict';
import { test } from 'node:test';
import * as O from './option.ts';
import { pipe } from './pipe.ts';

type User = { name: string; email: string | null };
const users = new Map<number, User>([
  [1, { name: 'kim', email: 'KIM@EXAMPLE.COM' }],
  [2, { name: 'lee', email: null }],
]);
const findUser = (id: number) => O.fromNullable(users.get(id));

const emailOf = (id: number) =>
  pipe(
    findUser(id),
    O.flatMap(u => O.fromNullable(u.email)),
    O.map(e => e.toLowerCase()),
    O.getOrElse(() => 'no-email'),
  );

test('composes map/flatMap/getOrElse with pipe', () => {
  assert.equal(emailOf(1), 'kim@example.com');
  assert.equal(emailOf(2), 'no-email');
  assert.equal(emailOf(3), 'no-email');
});

test('filter: None when the predicate fails', () => {
  assert.deepEqual(pipe(O.some(5), O.filter(n => n > 3)), O.some(5));
  assert.equal(pipe(O.some(1), O.filter(n => n > 3)).some, false);
});

test('match: folds both cases into one value', () => {
  const label = (id: number) =>
    pipe(
      findUser(id),
      O.match({
        some: u => u.name,
        none: () => 'guest',
      }),
    );
  assert.equal(label(1), 'kim');
  assert.equal(label(3), 'guest');
});

test('expect: throws with the message on None', () => {
  assert.equal(pipe(findUser(1), O.expect('user not found')).name, 'kim');
  assert.throws(() => pipe(findUser(3), O.expect('user not found')), /user not found/);
});

test('narrows on the some flag', () => {
  const user = findUser(1);
  if (user.some) {
    assert.equal(user.value.name, 'kim');
  }
});
