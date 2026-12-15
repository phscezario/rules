# Pull Requests

Every change reaches `develop` or `main` through a Pull Request. Pull requests are the main quality gate and the main knowledge-sharing artifact.

## Title

```text
[<KEY>] <type>(<scope>): <summary>
```

Example: `[PAY-123] feat(payments): prevent duplicate capture on retry`

- Include the task key when one exists; otherwise use the Conventional Commit format without the bracket.
- The squash-merge commit uses the PR title; keep it accurate.

## Description

Use `.github/pull_request_template.md` (copied by `init-project`). Minimum content:

- task/key and link to the Jira issue;
- what changed and why;
- how to test (commands/steps);
- acceptance criteria evidence;
- checklist (tests, quality gate, docs, breaking changes).

## Size and scope

- Target: ≤ 400 changed lines (excluding lockfiles/generated code). Above that, justify or split.
- One task per PR; no drive-by refactors or unrelated formatting.
- Separate refactor/enabler PRs from behavior PRs.
- Stacked PRs are acceptable when linked with `blocks` / `is blocked by`.

## Required checks

All checks must be green before merge:

- formatting verification and linting (ESLint, Stylelint, yamllint, hadolint, tflint, shellcheck, `dotnet format --verify-no-changes`);
- build and automated tests;
- dependency/secret/security scans when configured;
- schema/validation checks (`actionlint`, `kubeconform`, etc.).

## Review rules

- At least **one approval** from someone other than the author; for critical areas (auth, payments, infrastructure) require two or a CODEOWNERS review.
- All conversations resolved before merge.
- New commits dismiss stale approvals; re-request review after substantial changes.
- Draft PRs are welcome for early feedback but cannot be merged.

## Merge

- Squash merge into `develop` (see `governance/workflows/branching-strategy.md`).
- Use the PR title as the squash commit message.
- Delete the branch after merge.
- Move the task to Done only after merge and verification of acceptance criteria.

## Author checklist

- [ ] Branch follows `<type>/<KEY>-<short-title>`
- [ ] PR title follows `[<KEY>] <type>(<scope>): <summary>`
- [ ] Description explains what/why and links the task
- [ ] Acceptance criteria verified and evidenced
- [ ] Tests added/updated and passing
- [ ] Quality gate green
- [ ] Self-review done (read your own diff before requesting review)
- [ ] Docs/ADR updated when applicable
- [ ] Breaking changes documented
