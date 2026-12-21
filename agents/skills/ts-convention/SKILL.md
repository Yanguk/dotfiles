---
name: ts-convention
description: Conventions for writing, editing, or reviewing TypeScript/TSX (.ts/.tsx): loops, classes, variable declarations, control flow, React components and hooks.
---

# TypeScript conventions

Also read the `ts-fp` skill. For React components or hooks, also read [react/hooks.md](react/hooks.md).

The repo's tsconfig, eslint, and existing style win; these are defaults.

## 1. No `for (let ...)` loops

Never, not even in hot paths. Use what states the intent:

| Intent | Use |
|---|---|
| transform | `arr.map(...)` |
| filter | `arr.filter(...)` |
| aggregate | `arr.reduce(...)`; move a callback over 3 lines into a named function |
| side effects, sequential `await`, early exit | `for (const x of arr)`, not `forEach` |
| need the index | `arr.entries()` or `arr.map((x, i) => ...)` |
| numeric range | `range(start, end)`, `range(n).map(...)` |

Never use `for...in` on arrays.

Use the repo's `range` if it has one; otherwise add this to its shared utils (e.g. `src/libs/range.ts`):

```ts
/** Numbers from start up to, not including, end. range(3) → [0, 1, 2]; range(2, 5) → [2, 3, 4] */
export function range(start: number, end?: number): number[] {
  if (end === undefined) {
    return range(0, start);
  }
  return new Array(Math.max(0, end - start)).fill(0).map((_, i) => start + i);
}
```

For steps or reverse order, chain array methods: `range(5).map(k => k * 2)`, `range(n).reverse()`.

## 2. No `class`: closures and functions

Think Go: no classes, no inheritance, no `this`.

| Instead of | Use |
|---|---|
| `new X()` with methods and private fields | `newX()` keeping state in closure variables and returning the methods |
| static-only utility class | named-export functions |
| constructor injection | dependencies as `newX(deps)` arguments |
| `extends` | composition: `{ ...newBase(), extra }` |
| instance type | `type X = ReturnType<typeof newX>` |

```ts
export function newCounter(step: number) {
  const state = { count: 0 };
  return {
    increment: () => (state.count += step),
    reset: () => {
      state.count = 0;
    },
  };
}
export type Counter = ReturnType<typeof newCounter>;
```

Exceptions: custom errors (`class NotFoundError extends Error`) and frameworks that require classes (NestJS, TypeORM entities, React Error Boundary).

## 3. No `let`: `const`, extracted functions, early return

| Seems to need `let` | Use |
|---|---|
| simple conditional value | a ternary, never nested |
| 3+ branches | an extracted function with early returns |
| accumulating in a loop | `map`/`filter`/`reduce` |
| result of `try`/`catch` | a function that returns inside `try` |
| mutable closure state | properties of a `const state = { ... }` |

```ts
function shippingFee(user: User, order: Order): number {
  if (user.isVip || order.total >= 50_000) {
    return 0;
  }
  if (order.region === "jeju") {
    return 6_000;
  }
  return 3_000;
}
const fee = shippingFee(user, order);
```

Apart from closure `state`, don't mutate objects or arrays; create new ones (`{ ...obj, key }`, `[...arr, item]`).

## 4. Always brace control-flow bodies

`if`/`else`/`for`/`while`/`do` bodies always get braces and their own line, including one-line early returns: `if (!user) { return; }` on three lines, never `if (!user) return;`. Arrow expression bodies (`x => x * 2`) are exempt.
