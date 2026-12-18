# Development Guidelines

## TypeScript

- This section applies only when creating, modifying, or reviewing `.ts` or `.tsx` files.
- Before that work, read and follow the `ts-convention` and `ts-fp` skills.
- Do not read these skills for tasks that do not touch TypeScript files.

## Version Control

- Use Jujutsu (`jj`) instead of Git CLI.
- Use Conventional Commits; keep messages short. One intent per commit.
- Assign every newly created PR to yourself (`gh pr create --assignee @me`).

## Language

- Use Korean for all explanations and responses by default.
- Write code comments and documentation in the repo's existing language; default to Korean for new projects.

## Workflow

- If only asked a question, propose changes before editing files.
- Follow the repo's existing language/runtime/library versions; use latest stable only for new projects.
- Run CLI tools (e.g. `rg`) from PATH (nix-managed), not binaries bundled with the agent.

## Safety

- **Never commit `.env`** — commit only `.env.example`. Same for any file likely to hold secrets (e.g. `credentials.json`).
- **Stop before irreversible actions** — confirm intent before `git push --force`, `git reset --hard`, `jj git push` that rewinds or deletes remote bookmarks, `jj abandon`, `jj op restore`, schema migrations, removing/downgrading dependencies, calling external services, or deploying.
