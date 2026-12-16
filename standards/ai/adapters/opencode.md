# Adapter — OpenCode

`AGENTS.md` is the native entry point. OpenCode reads it directly, so no extra adapter file is required.

Detection markers used by the bootstrap scripts: `.opencode/`, `opencode.json`, or `opencode.jsonc`.

In imported projects, `AGENTS.md` points to:

- `docs/standards/` — snapshot of the playbook standards for the project's stacks;
- `standards.private/` — optional local/personal overrides;
- `docs/architecture/` and ADRs — project-specific decisions.
