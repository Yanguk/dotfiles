---
name: ts-fp
description: .ts/.tsx 파일을 작성·수정·리뷰할 때 ts-convention과 함께 항상 읽는다. 레포에 같은 역할의 FP 도구가 없으면 기존 스타일을 따르고, 도입은 사용자 확인 후에만 한다. 값이 없을 수 있으면 null/undefined 대신 Option, 실패 이유를 돌려줘야 하면 throw 대신 Result를 반환하고, map/flatMap/andThen/match 같은 커리 함수를 pipe(동기)·pipeAsync(비동기)로 이어 붙인다. 의존성 없는 파일을 복사해서 쓴다.
---

# FP 스타일: pipe + Option + Result

- 함수는 `pipe`/`flow`로 합성한다. 비동기 단계가 섞이면 `pipeAsync`/`flowAsync`를 쓴다.
- 값이 없을 수 있으면 `null`/`undefined` 대신 `Option<T>`를 반환한다.
- 실패 이유를 호출자에게 알려야 하면 `throw` 대신 `Result<T, E>`를 반환한다. `throw`는 버그(불변식 위반)에만 쓴다.

| 파일 | 내용 |
|---|---|
| [pipe.ts](pipe.ts) | `pipe`, `flow`, `pipeAsync`, `flowAsync` |
| [option.ts](option.ts) | `Option<T>`와 커리 함수 |
| [result.ts](result.ts) | `Result<T, E>`와 커리 함수 |

모두 의존성이 없고, 파일마다 `*.test.ts`(`node:test`)가 있다.

## 도입

1. 레포에 같은 역할의 도구(fp-ts, effect, neverthrow, 자체 `pipe`/`Option`/`Result` 등)가 있으면 그것을 쓰고, 이 파일들을 섞어 들이지 않는다.
2. 없으면 **복사하기 전에 사용자에게 확인한다** (공용 모듈 추가는 리뷰·합의 대상이다). 확인 전에는 레포의 기존 스타일을 따른다.
3. 확인되면 필요한 파일을 테스트와 함께 레포의 공용 util 위치(예: `src/libs/fp/`)에 복사한다. import 경로와 테스트 러너만 레포에 맞게 고친다.
4. 필요한 함수가 없으면 같은 스타일(data-last 커리 화살표 함수)로 그 파일에 추가한다.

## import

`map`처럼 이름이 겹치므로 Option과 Result는 네임스페이스로 가져온다.

```ts
import { flow, flowAsync, pipe, pipeAsync } from './fp/pipe.ts';
import * as O from './fp/option.ts';
import * as R from './fp/result.ts';
```

## Option

`Option<T>`는 순수 데이터다: `{ some: true, value } | { some: false }`.

```ts
const findUser = (id: number): O.Option<User> => O.fromNullable(users.get(id));

const emailOf = (id: number): string =>
  pipe(
    findUser(id),
    O.flatMap(user => O.fromNullable(user.email)),
    O.map(email => email.toLowerCase()),
    O.getOrElse(() => 'no-email'),
  );
```

## Result

`Result<T, E>`는 순수 데이터다: `{ ok: true, value } | { ok: false, error }`. 에러 타입은 `string`보다 구분 가능한 union으로 둔다.

```ts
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

const describeAge = (raw: string): string =>
  pipe(
    parseAge(raw),
    R.andThen(checkAdult),
    R.map(age => `${age}세`),
    R.match({
      ok: text => text,
      err: e => (e.type === 'minor' ? `미성년자: ${e.age}` : `정수 아님: ${e.raw}`),
    }),
  );

// 재사용할 파이프라인은 flow로 만든다
const validateAge = flow(parseAge, R.andThen(checkAdult)); // (raw: string) => Result<number, AgeError>
```

- throw하는 코드(JSON.parse, 외부 라이브러리)는 경계에서 `R.tryCatch(() => ..., cause => error)`로 감싼다.
- Option은 `R.fromOption(() => error)`로 Result로 바꾼다.

## 비동기: pipeAsync / flowAsync

각 단계가 Promise를 반환하면 await한 값을 다음 단계로 넘긴다. 동기 함수(`R.map` 등)와 비동기 함수를 섞어 쓸 수 있고, 결과는 항상 Promise다.

- reject될 수 있는 비동기 호출은 `R.tryCatchAsync(async () => ..., cause => error)`로 `Promise<Result>`로 만든다.
- 다음 단계가 `Promise<Result>`를 반환하면 `R.andThen` 대신 `R.andThenAsync`를 쓴다.

```ts
type FetchError = { type: 'network'; cause: unknown } | { type: 'invalid'; reason: string };

const fetchUser = (id: number): Promise<R.Result<User, FetchError>> =>
  R.tryCatchAsync(
    async () => {
      const res = await fetch(`/users/${id}`);
      return (await res.json()) as User;
    },
    (cause): FetchError => ({ type: 'network', cause }),
  );

const greet = (id: number): Promise<string> =>
  pipeAsync(
    id,
    fetchUser,                // 비동기
    R.andThen(validateUser),  // 동기 Result 단계: (user: User) => Result<User, FetchError>
    R.andThenAsync(saveUser), // 비동기 Result 단계: (user: User) => Promise<Result<User, FetchError>>
    R.map(user => `hi ${user.name}`),
    R.unwrapOr('guest'),
  );

const loadName = flowAsync(fetchUser, R.map(user => user.name)); // (id: number) => Promise<Result<string, FetchError>>
```

## 좁히기

pipe 밖에서 분기할 때는 판별 필드로 좁히고 early return 한다.

```ts
const user = findUser(id);
if (!user.some) {
  return;
}
use(user.value);

const age = parseAge(raw);
if (!age.ok) {
  return handle(age.error);
}
use(age.value);
```

## 함수 요약

| 하고 싶은 것 | Option (`O.`) | Result (`R.`) |
|---|---|---|
| 만들기 | `some`, `none`, `fromNullable` | `ok`, `err` |
| throw/reject를 감싸기 | – | `tryCatch`, `tryCatchAsync` |
| 값 변환 | `map` | `map`, `mapErr` |
| 실패할 수 있는 다음 단계 | `flatMap` | `andThen`, `andThenAsync` |
| 조건 걸기 | `filter` | – |
| 두 경우를 하나로 접기 | `match({ some, none })` | `match({ ok, err })` |
| 기본값으로 꺼내기 | `getOrElse(() => x)` | `unwrapOr(x)` |
| Option → Result | – | `fromOption(() => error)` |
| 버그일 때만 꺼내기 | `expect(msg)` | – |

`O.expect`는 "여기서 None이면 버그"인 곳에서만 쓴다. 정상 흐름에서 생길 수 있는 경우는 `match`나 `getOrElse`로 처리한다.
