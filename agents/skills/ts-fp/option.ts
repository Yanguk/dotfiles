export type Some<T> = { readonly some: true; readonly value: T };
export type None = { readonly some: false };
export type Option<T> = Some<T> | None;

export const some = <T>(value: T): Option<T> => ({ some: true, value });
export const none: Option<never> = { some: false };

/** None for null/undefined, otherwise Some. */
export const fromNullable = <T>(value: T | null | undefined): Option<T> =>
  value === null || value === undefined ? none : some(value);

// Everything below is data-last and curried, for use inside pipe/flow.

export const map =
  <A, B>(f: (a: A) => B) =>
  (o: Option<A>): Option<B> =>
    o.some ? some(f(o.value)) : none;

export const flatMap =
  <A, B>(f: (a: A) => Option<B>) =>
  (o: Option<A>): Option<B> =>
    o.some ? f(o.value) : none;

export const filter =
  <A>(predicate: (a: A) => boolean) =>
  (o: Option<A>): Option<A> =>
    o.some && predicate(o.value) ? o : none;

export const getOrElse =
  <A>(fallback: () => A) =>
  (o: Option<A>): A =>
    o.some ? o.value : fallback();

export const match =
  <A, B>(m: { some: (a: A) => B; none: () => B }) =>
  (o: Option<A>): B =>
    o.some ? m.some(o.value) : m.none();

/** Use only where None means a bug. */
export const expect =
  (msg: string) =>
  <A>(o: Option<A>): A => {
    if (!o.some) {
      throw new Error(msg);
    }
    return o.value;
  };
