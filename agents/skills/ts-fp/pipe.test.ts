import assert from 'node:assert/strict';
import { test } from 'node:test';
import { flow, pipe } from './pipe.ts';

const double = (n: number) => n * 2;
const toText = (n: number) => `${n}`;

test('pipe: 값을 왼쪽에서 오른쪽으로 통과시킨다', () => {
  assert.equal(pipe(3), 3);
  assert.equal(pipe(3, double, toText), '6');
});

test('flow: 합성한 함수를 만든다', () => {
  const sum = (a: number, b: number) => a + b;
  const sumThenDouble = flow(sum, double, toText);
  assert.equal(sumThenDouble(1, 2), '6');
});
