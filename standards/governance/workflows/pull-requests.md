# Pull Requests

Every change reaches `master` (or `develop` in full Git Flow) through a Pull Request. Pull requests are the main quality gate and the main knowledge-sharing artifact.

## Branch

- Branch names start with a prefix: `release/<task-number-or-feature>` in the simple flow (small teams), or `task/`, `feat/`, `fix/`, `chore/` (plus `hotfix/`, `docs/`, `refactor/`, `spike/`) in full Git Flow.
- Only branches prefixed with `release/` are treated as release branches by CI/CD; the other prefixes are in-progress task branches.
- One task = one branch = one PR. See `governance/workflows/branching-strategy.md`.

## Title

The PR title is a Conventional Commit header with a **mandatory prefix at the start**, in the same format used by commits:

```text
<type>(<scope>): <summary> (<KEY>)
```

- **type** (required, first token): `feat`, `fix`, `chore`, `version`, or `breaking` (core prefixes); extended: `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `revert`.
- **scope** (optional): affected module/bounded context, lowercase.
- **summary**: imperative, lowercase, no trailing period.
- **`(<KEY>)`**: task key appended when one exists.

Examples:

| Change | PR title |
|---|---|
| Feature | `feat(payments): prevent duplicate capture on retry (PAY-123)` |
| Bug fix | `fix(auth): handle expired refresh token (PAY-201)` |
| Maintenance | `chore(deps): update NuGet packages (PAY-205)` |
| Version / release | `version(release): bump version to 1.4.0 (PAY-220)` |
| Breaking change | `breaking(api): remove v1 capture endpoint (PAY-230)` |

Rules:

- The prefix is mandatory and must be the first token — never `[PAY-123] feat: ...` or a free-form title.
- A `breaking` PR must describe the breaking change and migration in the description.
- The PR title is validated by commitlint with the same config as commits: `echo "<PR title>" | npx commitlint`.
- The squash-merge commit uses the PR title; keep it accurate.

## Description

Use `.github/pull_request_template.md` (copied by `init-project`). Minimum content:

- task key and link to the Jira issue;
- what changed and why;
- how to test (commands/steps);
- acceptance criteria evidence;
- checklist (branches, commits, tests, quality gate, docs, breaking changes).

## Size and scope

- Target: ≤ 400 changed lines (excluding lockfiles/generated code). Above that, justify or split.
- One task per PR; no drive-by refactors or unrelated formatting.
- Separate refactor/enabler PRs from behavior PRs.
- Stacked PRs are acceptable when linked with `blocks` / `is blocked by`.

## Required checks

All checks must be green before merge:

- PR title prefix validation (commitlint) and branch prefix validation;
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

- Squash merge into `master` (simple flow) or `develop` (full Git Flow); `release/<X.Y.Z>` → `master` uses a merge commit and receives the release tag.
- Use the PR title as the squash commit message.
- Delete the branch after merge.
- Move the task to Done only after merge and verification of acceptance criteria.

## Author checklist

- [ ] Branch follows `<prefix>/<task-or-feature>` (`release/` in simple flow; `release/` or `feat/`, `fix/`, `chore/`, `task/` in Git Flow)
- [ ] PR title starts with `<type>(<scope>):` — `feat:`, `fix:`, `chore:`, `version:`, or `breaking:` — and includes the task key `(<KEY>)`
- [ ] Commits follow Conventional Commits with a `Refs: <KEY>` trailer
- [ ] Description explains what/why and links the task
- [ ] Acceptance criteria verified and evidenced
- [ ] Tests added/updated and passing
- [ ] Quality gate green
- [ ] Self-review done (read your own diff before requesting review)
- [ ] Docs/ADR updated when applicable
- [ ] Breaking changes documented in the description (`breaking:` prefix)
