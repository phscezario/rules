# Context Management

Agents should receive a thin index, not thousands of lines of rules on every interaction.

## Rule hierarchy

1. **Global:** `ai/core/` — how the agent plans, implements, validates, and reports.
2. **Domain:** `ai/domains/` — frontend, backend, infrastructure specifics.
3. **Project:** project architecture, stack, decisions, and constraints (`docs/architecture/`, ADRs).
4. **Task:** the issue description and acceptance criteria.
5. **Private (optional):** `standards.private/` for local/personal overrides; never shared.

When instructions conflict, the more specific rule wins for that project, except mandatory security and quality rules, which cannot be relaxed without explicit human approval.

## Loading strategy

- Always load `AGENTS.md` first.
- Load only the domain and stack documents relevant to the task.
- Prefer file paths and small targeted reads over pasting entire documents.
- Keep a short summary of decisions and open questions during long tasks.
- When context is missing (a term, contract, or business rule), ask — do not guess.

## Project snapshot

`init-project` copies the relevant standards into `docs/standards/` and writes `.standards.json` with the playbook version, stacks, and generated files. Regenerate with the script / update from the playbook when the version changes; keep project-specific decisions in `docs/architecture/` and ADRs.
