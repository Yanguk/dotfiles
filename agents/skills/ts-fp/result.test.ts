import assert from 'node:assert/strict';
import { test } from 'node:test';
import * as O from './option.ts';
import { flow, flowAsync, pipe, pipeAsync } from './pipe.ts';
import * as R from './result.ts';

const parseAge = (raw: string): R.Result<number, string> => {
  const age = Number(raw);
  if (raw.trim() === '' || !Number.isInteger(age)) {
    return R.err(`정수가 아님: ${raw}`);
  }
  return R.ok(age);
};

const checkAdult = (age: number): R.Result<number, string> =>
  age >= 19 ? R.ok(age) : R.err(`미성년자: ${age}`);

test('andThen/map/match를 pipe로 조합한다', () => {
  const message = (raw: string) =>
    pipe(
      parseAge(raw),
      R.andThen(checkAdult),
      R.map(age => `${age}세`),
      R.match({
        ok: text => text,
        err: error => `에러: ${error}`,
      }),
    );
  assert.equal(message('20'), '20세');
  assert.equal(message('10'), '에러: 미성년자: 10');
  assert.equal(message(''), '에러: 정수가 아님: ');
});

test('flow로 재사용할 파이프라인을 만든다', () => {
  const validateAge = flow(parseAge, R.andThen(checkAdult), R.unwrapOr(0));
  assert.equal(validateAge('30'), 30);
  assert.equal(validateAge('abc'), 0);
});

test('mapErr: 에러 타입을 바꾼다', () => {
  const r = pipe(
    parseAge('x'),
    R.mapErr(msg => ({ code: 400, msg })),
  );
  assert.equal(r.ok, false);
  if (!r.ok) {
    assert.equal(r.error.code, 400);
  }
});

test('fromOption: None이면 주어진 에러로 바꾼다', () => {
  assert.deepEqual(pipe(O.some('kim'), R.fromOption(() => 'not-found')), R.ok('kim'));
  assert.deepEqual(pipe(O.none, R.fromOption(() => 'not-found')), R.err('not-found'));
});

test('tryCatch: throw를 Result로 바꾼다', () => {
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
    () => `유저 없음: ${id}`,
  );

const saveName = async (user: User): Promise<R.Result<User, string>> =>
  user.name === '' ? R.err('이름 없음') : R.ok(user);

test('pipeAsync: 동기/비동기 단계를 섞어 조합한다', async () => {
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

test('flowAsync: 비동기 파이프라인 함수를 만든다', async () => {
  const nameOf = flowAsync(fetchUser, R.map(user => user.name));
  assert.deepEqual(await nameOf(1), R.ok('kim'));
  assert.deepEqual(await nameOf(2), R.err('유저 없음: 2'));
});
