# GEMINI.md

Read and follow `AGENTS.md` before any change.

- Apply the standards under `standards/ai/`, `standards/governance/`, and the stack folders (`standards/frontend/`, `standards/backend/`, `standards/infrastructure/`).
- In imported projects, the snapshot lives in `docs/standards/` and `standards.private/` (if present).
- Run lint, format check, build, and tests; report the exact commands and results.
- Never assume business requirements; ask when acceptance criteria are unclear.
- Never run a git command that changes the repository, index, working tree, or remote (`commit`, `push`, `pull`, `fetch`, `merge`, `rebase`, `checkout`, `stash`, `reset`, ...) without a direct order from the user; read-only commands (`status`, `diff`, `log`, `show`, `blame`) are allowed.
