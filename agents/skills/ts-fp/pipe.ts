/**
 * Passes a value through the functions left to right.
 * pipe(x, f, g) === g(f(x))
 */
export function pipe<A>(a: A): A;
export function pipe<A, B>(a: A, ab: (a: A) => B): B;
export function pipe<A, B, C>(a: A, ab: (a: A) => B, bc: (b: B) => C): C;
export function pipe<A, B, C, D>(a: A, ab: (a: A) => B, bc: (b: B) => C, cd: (c: C) => D): D;
export function pipe<A, B, C, D, E>(
  a: A,
  ab: (a: A) => B,
  bc: (b: B) => C,
  cd: (c: C) => D,
  de: (d: D) => E,
): E;
export function pipe<A, B, C, D, E, F>(
  a: A,
  ab: (a: A) => B,
  bc: (b: B) => C,
  cd: (c: C) => D,
  de: (d: D) => E,
  ef: (e: E) => F,
): F;
export function pipe<A, B, C, D, E, F, G>(
  a: A,
  ab: (a: A) => B,
  bc: (b: B) => C,
  cd: (c: C) => D,
  de: (d: D) => E,
  ef: (e: E) => F,
  fg: (f: F) => G,
): G;
export function pipe<A, B, C, D, E, F, G, H>(
  a: A,
  ab: (a: A) => B,
  bc: (b: B) => C,
  cd: (c: C) => D,
  de: (d: D) => E,
  ef: (e: E) => F,
  fg: (f: F) => G,
  gh: (g: G) => H,
): H;
export function pipe(a: unknown, ...fns: Array<(x: unknown) => unknown>): unknown {
  return fns.reduce((acc, fn) => fn(acc), a);
}

/**
 * Composes the functions left to right into a new function.
 * flow(f, g)(x) === g(f(x))
 */
export function flow<A extends ReadonlyArray<unknown>, B>(ab: (...a: A) => B): (...a: A) => B;
export function flow<A extends ReadonlyArray<unknown>, B, C>(
  ab: (...a: A) => B,
  bc: (b: B) => C,
): (...a: A) => C;
export function flow<A extends ReadonlyArray<unknown>, B, C, D>(
  ab: (...a: A) => B,
  bc: (b: B) => C,
  cd: (c: C) => D,
): (...a: A) => D;
export function flow<A extends ReadonlyArray<unknown>, B, C, D, E>(
  ab: (...a: A) => B,
  bc: (b: B) => C,
  cd: (c: C) => D,
  de: (d: D) => E,
): (...a: A) => E;
export function flow<A extends ReadonlyArray<unknown>, B, C, D, E, F>(
  ab: (...a: A) => B,
  bc: (b: B) => C,
  cd: (c: C) => D,
  de: (d: D) => E,
  ef: (e: E) => F,
): (...a: A) => F;
export function flow(
  first: (...args: ReadonlyArray<unknown>) => unknown,
  ...rest: Array<(x: unknown) => unknown>
): (...args: ReadonlyArray<unknown>) => unknown {
  return (...args) => rest.reduce((acc, fn) => fn(acc), first(...args));
}

/**
 * Async pipe: awaits each step's Promise before passing the value on.
 * Sync and async steps can be mixed; the result is always a Promise.
 */
export function pipeAsync<A, B>(
  a: A,
  ab: (a: Awaited<A>) => B,
): Promise<Awaited<B>>;
export function pipeAsync<A, B, C>(
  a: A,
  ab: (a: Awaited<A>) => B,
  bc: (b: Awaited<B>) => C,
): Promise<Awaited<C>>;
export function pipeAsync<A, B, C, D>(
  a: A,
  ab: (a: Awaited<A>) => B,
  bc: (b: Awaited<B>) => C,
  cd: (c: Awaited<C>) => D,
): Promise<Awaited<D>>;
export function pipeAsync<A, B, C, D, E>(
  a: A,
  ab: (a: Awaited<A>) => B,
  bc: (b: Awaited<B>) => C,
  cd: (c: Awaited<C>) => D,
  de: (d: Awaited<D>) => E,
): Promise<Awaited<E>>;
export function pipeAsync<A, B, C, D, E, F>(
  a: A,
  ab: (a: Awaited<A>) => B,
  bc: (b: Awaited<B>) => C,
  cd: (c: Awaited<C>) => D,
  de: (d: Awaited<D>) => E,
  ef: (e: Awaited<E>) => F,
): Promise<Awaited<F>>;
export function pipeAsync<A, B, C, D, E, F, G>(
  a: A,
  ab: (a: Awaited<A>) => B,
  bc: (b: Awaited<B>) => C,
  cd: (c: Awaited<C>) => D,
  de: (d: Awaited<D>) => E,
  ef: (e: Awaited<E>) => F,
  fg: (f: Awaited<F>) => G,
): Promise<Awaited<G>>;
export function pipeAsync<A, B, C, D, E, F, G, H>(
  a: A,
  ab: (a: Awaited<A>) => B,
  bc: (b: Awaited<B>) => C,
  cd: (c: Awaited<C>) => D,
  de: (d: Awaited<D>) => E,
  ef: (e: Awaited<E>) => F,
  fg: (f: Awaited<F>) => G,
  gh: (g: Awaited<G>) => H,
): Promise<Awaited<H>>;
export function pipeAsync<A, B, C, D, E, F, G, H, I>(
  a: A,
  ab: (a: Awaited<A>) => B,
  bc: (b: Awaited<B>) => C,
  cd: (c: Awaited<C>) => D,
  de: (d: Awaited<D>) => E,
  ef: (e: Awaited<E>) => F,
  fg: (f: Awaited<F>) => G,
  gh: (g: Awaited<G>) => H,
  hi: (h: Awaited<H>) => I,
): Promise<Awaited<I>>;
export function pipeAsync(a: unknown, ...fns: Array<(x: unknown) => unknown>): Promise<unknown> {
  return fns.reduce<Promise<unknown>>(async (acc, fn) => fn(await acc), Promise.resolve(a));
}

/**
 * Async flow: awaits each step's Promise before passing the value on.
 */
export function flowAsync<A extends ReadonlyArray<unknown>, B>(
  ab: (...a: A) => B,
): (...a: A) => Promise<Awaited<B>>;
export function flowAsync<A extends ReadonlyArray<unknown>, B, C>(
  ab: (...a: A) => B,
  bc: (b: Awaited<B>) => C,
): (...a: A) => Promise<Awaited<C>>;
export function flowAsync<A extends ReadonlyArray<unknown>, B, C, D>(
  ab: (...a: A) => B,
  bc: (b: Awaited<B>) => C,
  cd: (c: Awaited<C>) => D,
): (...a: A) => Promise<Awaited<D>>;
export function flowAsync<A extends ReadonlyArray<unknown>, B, C, D, E>(
  ab: (...a: A) => B,
  bc: (b: Awaited<B>) => C,
  cd: (c: Awaited<C>) => D,
  de: (d: Awaited<D>) => E,
): (...a: A) => Promise<Awaited<E>>;
export function flowAsync<A extends ReadonlyArray<unknown>, B, C, D, E, F>(
  ab: (...a: A) => B,
  bc: (b: Awaited<B>) => C,
  cd: (c: Awaited<C>) => D,
  de: (d: Awaited<D>) => E,
  ef: (e: Awaited<E>) => F,
): (...a: A) => Promise<Awaited<F>>;
export function flowAsync(
  first: (...args: ReadonlyArray<unknown>) => unknown,
  ...rest: Array<(x: unknown) => unknown>
): (...args: ReadonlyArray<unknown>) => Promise<unknown> {
  return (...args) => rest.reduce<Promise<unknown>>(async (acc, fn) => fn(await acc), Promise.resolve(first(...args)));
}
