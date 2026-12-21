import assert from 'node:assert/strict';
import { test } from 'node:test';
import { flow, pipe } from './pipe.ts';

const double = (n: number) => n * 2;
const toText = (n: number) => `${n}`;

test('pipe: passes a value left to right', () => {
  assert.equal(pipe(3), 3);
  assert.equal(pipe(3, double, toText), '6');
});

test('flow: builds a composed function', () => {
  const sum = (a: number, b: number) => a + b;
  const sumThenDouble = flow(sum, double, toText);
  assert.equal(sumThenDouble(1, 2), '6');
});
