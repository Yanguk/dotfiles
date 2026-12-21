---
name: ts-fp
description: Always read with ts-convention when writing, editing, or reviewing .ts/.tsx. Return Option instead of null/undefined and Result instead of throwing, composed with pipe/pipeAsync. Dependency-free files to copy in, only after user approval.
---

# FP style: pipe + Option + Result

- Compose with `pipe`/`flow`; use `pipeAsync`/`flowAsync` when steps are async.
- Return `Option<T>` instead of `null`/`undefined` when a value may be absent.
- Return `Result<T, E>` instead of throwing when the caller needs the failure reason; make `E` a discriminated union, not `string`. Throw only for bugs.

Files, dependency-free, each with a `node:test` `*.test.ts`: [pipe.ts](pipe.ts), [option.ts](option.ts), [result.ts](result.ts).

## Adoption

1. If the repo has equivalents (fp-ts, effect, neverthrow, its own pipe/Option/Result), use those and don't mix these in.
2. Otherwise **ask the user before copying**; until then, follow the repo's existing style.
3. Once approved, copy the needed files with their tests into the repo's shared utils (e.g. `src/libs/fp/`), changing only import paths and the test runner.
4. Add missing functions to those files in the same style (data-last curried arrow functions).

## Usage

```ts
import { flow, pipe, pipeAsync } from './fp/pipe.ts';
import * as O from './fp/option.ts'; // namespaces: names like `map` collide
import * as R from './fp/result.ts';

const emailOf = (id: number): string =>
  pipe(
    O.fromNullable(users.get(id)),
    O.flatMap(user => O.fromNullable(user.email)),
    O.map(email => email.toLowerCase()),
    O.getOrElse(() => 'no-email'),
  );

type AgeError = { type: 'not-integer'; raw: string } | { type: 'minor'; age: number };

const parseAge = (raw: string): R.Result<number, AgeError> => {
  const age = Number(raw);
  if (raw.trim() === '' || !Number.isInteger(age)) {
    return R.err({ type: 'not-integer', raw });
  }
  return R.ok(age);
};
const checkAdult = (age: number): R.Result<number, AgeError> =>
  age >= 19 ? R.ok(age) : R.err({ type: 'minor', age });

const validateAge = flow(parseAge, R.andThen(checkAdult)); // reusable pipeline

const describeAge = (raw: string): string =>
  pipe(
    validateAge(raw),
    R.match({
      ok: age => `${age} years`,
      err: e => (e.type === 'minor' ? `minor: ${e.age}` : `not an integer: ${e.raw}`),
    }),
  );

const greet = (id: number): Promise<string> =>
  pipeAsync(
    id,
    fetchUser,                // Promise<Result>, built with R.tryCatchAsync
    R.andThen(validateUser),  // sync Result step
    R.andThenAsync(saveUser), // async Result step
    R.map(user => `hi ${user.name}`),
    R.unwrapOr('guest'),
  );
```

- Wrap throwing or rejecting code at the boundary with `R.tryCatch` / `R.tryCatchAsync(fn, cause => error)`.
- Outside a pipe, narrow on `.some` / `.ok` and return early.
- Use `O.expect(msg)` only where None means a bug; handle normal cases with `match`/`getOrElse`.

## Functions

| Goal | Option (`O.`) | Result (`R.`) |
|---|---|---|
| create | `some`, `none`, `fromNullable` | `ok`, `err`, `fromOption(() => e)` |
| wrap throw/reject | – | `tryCatch`, `tryCatchAsync` |
| transform | `map` | `map`, `mapErr` |
| chain a fallible step | `flatMap` | `andThen`, `andThenAsync` |
| filter | `filter` | – |
| fold both cases | `match({ some, none })` | `match({ ok, err })` |
| unwrap with default | `getOrElse(() => x)` | `unwrapOr(x)` |
| unwrap or throw (bugs only) | `expect(msg)` | – |
