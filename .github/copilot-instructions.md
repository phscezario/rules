# GitHub Copilot Instructions

This project follows the Personal Engineering Standards playbook.

Read `AGENTS.md` first, then the relevant standards:

- Task standard: `standards/governance/task-management/jira-task-standard.md` (or `docs/standards/governance/...` in projects).
- JavaScript/TypeScript: `standards/frontend/javascript/` and `standards/frontend/typescript/`.
- C#/.NET: `standards/backend/dotnet/`.
- Infrastructure: `standards/infrastructure/`.
- AI rules: `standards/ai/core/`.

Mandatory rules for generated code:

- JS/TS: 2 spaces, semicolons always, single quotes (backticks for apostrophes/interpolation), braces everywhere, `else` on a new line, never `} else {`.
- C#: 4 spaces, Allman braces, braces mandatory for `if`/`else`/loops, arrow bodies (`=>`) on the next line, double-quoted strings.
- Add or update tests for every behavior change.
- Branches start with `release/` (simple flow; only `release/*` is a release branch) or `feat/`, `fix/`, `chore/`, `task/` (full Git Flow).
- Commits and PR titles start with a mandatory prefix: `feat:`, `fix:`, `chore:`, `version:`, or `breaking:`; include a `Refs: <TASK-KEY>` trailer.
- Run the project quality gate before finishing; do not claim checks that were not run.
- Never run a git command that changes the repository, index, working tree, or remote (`commit`, `push`, `pull`, `fetch`, `merge`, `rebase`, `checkout`, `stash`, `reset`, ...) without a direct order from the user; read-only commands (`status`, `diff`, `log`, `show`, `blame`) are allowed.
