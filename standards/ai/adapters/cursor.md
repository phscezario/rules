# Adapter — Cursor

Entry point: `.cursor/rules/standards.mdc` with frontmatter:

```markdown
---
description: Personal Engineering Standards — mandatory rules for all code changes
globs: ["**/*"]
alwaysApply: true
---

Follow `AGENTS.md` and the standards in `docs/standards/`.

- Never run a git command that changes the repository, index, working tree, or remote (`commit`, `push`, `pull`, `fetch`, `merge`, `rebase`, `checkout`, `stash`, `reset`, ...) without a direct order from the user; read-only commands (`status`, `diff`, `log`, `show`, `blame`) are allowed.
```
