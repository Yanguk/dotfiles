import type { Option } from './option.ts';

export type Ok<T> = { readonly ok: true; readonly value: T };
export type Err<E> = { readonly ok: false; readonly error: E };
export type Result<T, E> = Ok<T> | Err<E>;

export const ok = <T>(value: T): Result<T, never> => ({ ok: true, value });
export const err = <E>(error: E): Result<never, E> => ({ ok: false, error });

/** Runs a sync function that may throw and returns a Result. */
export const tryCatch = <T, E>(f: () => T, onError: (cause: unknown) => E): Result<T, E> => {
  try {
    return ok(f());
  } catch (cause) {
    return err(onError(cause));
  }
};

/** Runs an async function that may reject and returns a Promise<Result>. */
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

// Everything below is data-last and curried, for use inside pipe/flow.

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

/** Async andThen, for use inside pipeAsync/flowAsync. */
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

/** Option to Result; None becomes onNone() as the error. */
export const fromOption =
  <E>(onNone: () => E) =>
  <T>(o: Option<T>): Result<T, E> =>
    o.some ? ok(o.value) : err(onNone());
