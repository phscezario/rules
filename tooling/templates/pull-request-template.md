## Summary

<!-- PR title must start with a commit prefix: feat: / fix: / chore: / version: / breaking: -->
<!-- Example: feat(payments): prevent duplicate capture on retry (PAY-123) -->

- Task: `<[ProjectName] - Title or JIRA-KEY>`
- Jira/Issue: `<link>`
- Branch: `<prefix>/<KEY>-<short-title>` (`release/` in simple flow; `feat/`, `fix/`, `chore/`, `task/` in full Git Flow)

## Changes

- `<bullet list of the main changes>`

## How to test

1. `<step>`
2. `<step>`

## Checklist

- [ ] Branch follows `<prefix>/<task-or-feature>` (`release/` in simple flow; `release/` or `feat/`, `fix/`, `chore/`, `task/` in Git Flow)
- [ ] PR title starts with `<type>(<scope>):` — `feat:`, `fix:`, `chore:`, `version:`, or `breaking:` — and includes `(<KEY>)`
- [ ] Commits follow Conventional Commits with a `Refs: <KEY>` trailer
- [ ] Acceptance criteria verified (list them below)
- [ ] Automated tests added/updated and passing
- [ ] Lint/format/quality gate green
- [ ] No secrets, debug code, or unrelated changes
- [ ] New and changed flows log their outcome as structured events
- [ ] Internal docs updated (or reason why not)
- [ ] External docs updated (or reason why not)
- [ ] ADR added when a decision requires it
- [ ] Breaking changes documented and communicated (`breaking:` prefix)

## Acceptance criteria evidence

| Criterion | Evidence (test/command) |
|---|---|
| AC1 | `<test name or command output>` |

## Screenshots / notes

<!-- Optional -->
