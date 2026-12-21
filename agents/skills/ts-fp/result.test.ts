import assert from 'node:assert/strict';
import { test } from 'node:test';
import * as O from './option.ts';
import { flow, flowAsync, pipe, pipeAsync } from './pipe.ts';
import * as R from './result.ts';

const parseAge = (raw: string): R.Result<number, string> => {
  const age = Number(raw);
  if (raw.trim() === '' || !Number.isInteger(age)) {
    return R.err(`not an integer: ${raw}`);
  }
  return R.ok(age);
};

const checkAdult = (age: number): R.Result<number, string> =>
  age >= 19 ? R.ok(age) : R.err(`minor: ${age}`);

test('composes andThen/map/match with pipe', () => {
  const message = (raw: string) =>
    pipe(
      parseAge(raw),
      R.andThen(checkAdult),
      R.map(age => `${age} years`),
      R.match({
        ok: text => text,
        err: error => `error: ${error}`,
      }),
    );
  assert.equal(message('20'), '20 years');
  assert.equal(message('10'), 'error: minor: 10');
  assert.equal(message(''), 'error: not an integer: ');
});

test('flow builds a reusable pipeline', () => {
  const validateAge = flow(parseAge, R.andThen(checkAdult), R.unwrapOr(0));
  assert.equal(validateAge('30'), 30);
  assert.equal(validateAge('abc'), 0);
});

test('mapErr: changes the error type', () => {
  const r = pipe(
    parseAge('x'),
    R.mapErr(msg => ({ code: 400, msg })),
  );
  assert.equal(r.ok, false);
  if (!r.ok) {
    assert.equal(r.error.code, 400);
  }
});

test('fromOption: None becomes the given error', () => {
  assert.deepEqual(pipe(O.some('kim'), R.fromOption(() => 'not-found')), R.ok('kim'));
  assert.deepEqual(pipe(O.none, R.fromOption(() => 'not-found')), R.err('not-found'));
});

test('tryCatch: turns a throw into a Result', () => {
  const parseJson = (raw: string) =>
    R.tryCatch(
      (): unknown => JSON.parse(raw),
      () => 'invalid-json',
    );
  assert.deepEqual(parseJson('{"a":1}'), R.ok({ a: 1 }));
  assert.deepEqual(parseJson('{'), R.err('invalid-json'));
});

type User = { id: number; name: string };
const db = new Map<number, User>([[1, { id: 1, name: 'kim' }]]);

const fetchUser = (id: number): Promise<R.Result<User, string>> =>
  R.tryCatchAsync(
    async () => {
      const user = db.get(id);
      if (!user) {
        throw new Error('404');
      }
      return user;
    },
    () => `user not found: ${id}`,
  );

const saveName = async (user: User): Promise<R.Result<User, string>> =>
  user.name === '' ? R.err('missing name') : R.ok(user);

test('pipeAsync: mixes sync and async steps', async () => {
  const greet = (id: number) =>
    pipeAsync(
      id,
      fetchUser,
      R.andThenAsync(saveName),
      R.map(user => `hi ${user.name}`),
      R.unwrapOr('guest'),
    );
  assert.equal(await greet(1), 'hi kim');
  assert.equal(await greet(2), 'guest');
});

test('flowAsync: builds an async pipeline function', async () => {
  const nameOf = flowAsync(fetchUser, R.map(user => user.name));
  assert.deepEqual(await nameOf(1), R.ok('kim'));
  assert.deepEqual(await nameOf(2), R.err('user not found: 2'));
});
