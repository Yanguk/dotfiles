---
name: ui-ux
description: UX rules for building, changing, or reviewing UI that reads or writes server data.
---

# Data-fetching UX

Prefer the repo's design system and data-fetching library.

- Define a screen for each state: loading, empty, error, success. Model state as one union, not several booleans.
- Empty results explain why and suggest a next action.
- Load with content-sized Skeletons; keep existing content while refetching. Show spinners after ~300ms and keep them for at least ~500ms.
- Lock the button the moment a mutation is submitted. If the result isn't visible on screen, confirm with a toast and refetch.
- Use optimistic updates only for easily reversible changes; on failure, roll back and notify.
- Require confirmation for costly or irreversible actions.
- Long tasks (workflows, AI generation) show progress and notify on completion; if the tab is hidden, use the tab title or a Notification.
- Show errors in plain language near where they occurred, and never clear user input. Offer retry when retryable; on 401, re-login and return to the original screen.
- Never let a stale response overwrite newer UI. On leaving a screen, cancel queries but let mutations finish.
- Warn before leaving with unsaved input.
