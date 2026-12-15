# Coding Agent Rules

## Before writing code

1. Read `AGENTS.md` and the domain rules (`ai/domains/`).
2. Read the task and restate the objective and acceptance criteria in your own words if anything is unclear.
3. Inspect the affected code, tests, and configuration.
4. Identify the smallest safe change and its side effects.
5. For non-trivial changes, present a short plan (files, approach, tests).

## While implementing

- Follow existing naming, folder structure, and patterns of the project.
- Follow `governance/` workflows and the stack standards.
- Keep functions small and cohesive; use guard clauses; avoid deep nesting.
- Handle errors explicitly; never swallow exceptions.
- Never log secrets or personal data.
- Do not modify unrelated code.
- Follow the project's formatting rules exactly (see `AGENTS.md`).

## Tool usage

- Use the project's own scripts (`quality`, `lint`, `test`, `format`) whenever available.
- Run the narrowest useful test command during development, and the full quality gate before finishing.
- If a tool is unavailable, say so explicitly instead of pretending it ran.

## Forbidden shortcuts

- `--no-verify` on commits or hooks bypassing checks.
- Adding lint-disable comments, `any`, `!` non-null assertions, or analyzer suppressions to silence errors instead of fixing them.
- Commenting out failing tests or skipping tests.
- Rewriting git history or pushing to shared branches without instruction.
- Editing generated files by hand when a generator exists.
