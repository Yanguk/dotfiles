@office.md

# Development Guidelines

> 이 파일(`AGENT.md`)과 `office.md`가 충돌하면 이 파일이 우선한다.

## TypeScript

- MUST read and follow the `ts-convention` and `ts-fp` skills before creating, modifying, or reviewing any `.ts`/`.tsx` files.
- `ts-convention` rule 4 (braces) applies even if the repository style differs.

## Version Control

- Use Jujutsu (`jj`) instead of Git CLI.
- If the repository has no `.jj` directory, ask for permission before running `jj git init --colocate`.
- Never initialize or modify repository version control without confirmation.

## Pull Requests

- Assign every newly created PR to yourself by default.

## Language

- Use Korean for all explanations and responses by default.
- Keep code, identifiers, and technical terms in their original English.
- Write code comments and documentation in Korean unless requested otherwise.

## Git Conventions

- Prefer following the Conventional Commits specification when writing commit messages.
- Keep commit messages concise and focused.
