import type { Option } from './option.ts';

export type Ok<T> = { readonly ok: true; readonly value: T };
export type Err<E> = { readonly ok: false; readonly error: E };
export type Result<T, E> = Ok<T> | Err<E>;

export const ok = <T>(value: T): Result<T, never> => ({ ok: true, value });
export const err = <E>(error: E): Result<never, E> => ({ ok: false, error });

/** throw할 수 있는 동기 함수를 실행해 Result로 받는다. */
export const tryCatch = <T, E>(f: () => T, onError: (cause: unknown) => E): Result<T, E> => {
  try {
    return ok(f());
  } catch (cause) {
    return err(onError(cause));
  }
};

/** reject될 수 있는 비동기 함수를 실행해 Promise<Result>로 받는다. */
export const tryCatchAsync = async <T, E>(
  f: () => Promise<T>,
  onError: (cause: unknown) => E,
): Promise<Result<T, E>> => {
  try {
    return ok(await f());
  } catch (cause) {
    return err(onError(cause));
  }
};

// 아래는 모두 data-last 커리 함수라서 pipe/flow 안에서 쓴다.

export const map =
  <T, U>(f: (t: T) => U) =>
  <E>(r: Result<T, E>): Result<U, E> =>
    r.ok ? ok(f(r.value)) : r;

export const mapErr =
  <E, F>(f: (e: E) => F) =>
  <T>(r: Result<T, E>): Result<T, F> =>
    r.ok ? r : err(f(r.error));

export const andThen =
  <T, U, F>(f: (t: T) => Result<U, F>) =>
  <E>(r: Result<T, E>): Result<U, E | F> =>
    r.ok ? f(r.value) : r;

/** andThen의 비동기 버전. pipeAsync/flowAsync 안에서 쓴다. */
export const andThenAsync =
  <T, U, F>(f: (t: T) => Promise<Result<U, F>>) =>
  async <E>(r: Result<T, E>): Promise<Result<U, E | F>> =>
    r.ok ? f(r.value) : r;

export const unwrapOr =
  <T>(fallback: T) =>
  <E>(r: Result<T, E>): T =>
    r.ok ? r.value : fallback;

export const match =
  <T, E, A>(m: { ok: (t: T) => A; err: (e: E) => A }) =>
  (r: Result<T, E>): A =>
    r.ok ? m.ok(r.value) : m.err(r.error);

/** Option을 Result로. None이면 onNone()을 에러로 쓴다. */
export const fromOption =
  <E>(onNone: () => E) =>
  <T>(o: Option<T>): Result<T, E> =>
    o.some ? ok(o.value) : err(onNone());
