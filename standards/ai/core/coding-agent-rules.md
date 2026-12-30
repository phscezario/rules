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

## Git operations

Never run a git command that changes the repository, index, working tree, or remote without a direct order from the user for that action. This covers `commit`, `push`, `pull`, `fetch`, `merge`, `rebase`, `cherry-pick`, `checkout`/`switch`, `branch`, `tag`, `stash`, `reset`, `restore`, `clean`, `add`/`rm`/`mv`, and opening or merging pull requests. The user reviews all code before it enters git, so leave changes in the working tree for review. Read-only commands (`status`, `diff`, `log`, `show`, `blame`) are allowed. Approval for one action does not extend to later ones.

## Forbidden shortcuts

- `--no-verify` on commits or hooks bypassing checks.
- Adding lint-disable comments, `any`, `!` non-null assertions, or analyzer suppressions to silence errors instead of fixing them.
- Commenting out failing tests or skipping tests.
- Committing, pushing, pulling, rewriting history, or any other state-changing git command without a direct order (see Git operations).
- Editing generated files by hand when a generator exists.
