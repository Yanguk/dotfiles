# React hooks

## 1. Logic goes in event handlers, not `useEffect`

Logic caused by a user action belongs in that action's handler. Don't watch state with an effect to trigger it.

| Instead of an effect that | Do |
|---|---|
| calls an API, toasts, or logs when state changes | it in the handler that changes the state |
| updates state B when state A changes | update both in the handler, or derive B during render |
| resets state when a prop changes | change the component's `key` in the parent |
| calls `onChange` when state changes | call it in the same handler |

```tsx
// ✗
useEffect(() => {
  if (submitted) {
    void postOrder(form);
  }
}, [submitted]);

// ✓
const handleSubmit = async () => {
  await postOrder(form);
  showToast("Order placed");
};
```

Effects are only for syncing with systems outside React while the component is on screen (DOM APIs, third-party widgets, WebSockets), and always return a cleanup. Prefer `useSyncExternalStore` for external stores and the repo's data-fetching library over fetching in effects.

Rule of thumb: runs because the user did something → handler; runs because the component is on screen → effect.

## 2. `useRef` only for DOM elements

Keep remembered values in `useState`; changing a ref doesn't re-render, so the screen drifts from the value. A non-DOM ref (timer id, `AbortController`, latest callback, third-party instance) goes inside a named custom hook, with a comment on why it isn't state.

```tsx
export function useInterval(callback: () => void, ms: number) {
  // Ref so the latest callback runs without resetting the interval every render
  const callbackRef = useRef(callback);
  useEffect(() => {
    callbackRef.current = callback;
  }, [callback]);
  useEffect(() => {
    const id = window.setInterval(() => callbackRef.current(), ms);
    return () => clearInterval(id);
  }, [ms]);
}
```
