# CLAUDE.md

@AGENTS.md

Additional Claude Code guidance:

- Follow `AGENTS.md` and the standards under `docs/standards/` (in projects) or the playbook folders (in this repository).
- Never claim a check passed without running it. Report the exact commands executed.
- Before editing, explain the plan for non-trivial changes and list the files you will touch.
- Keep answers concise and in the user's language.
- Never run a git command that changes the repository, index, working tree, or remote (`commit`, `push`, `pull`, `fetch`, `merge`, `rebase`, `checkout`, `stash`, `reset`, ...) without a direct order from the user; read-only commands (`status`, `diff`, `log`, `show`, `blame`) are allowed.
