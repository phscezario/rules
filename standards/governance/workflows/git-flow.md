# Git Flow

Branch model and lifecycle rules for projects using the playbook. Two profiles are supported — pick one per repository and document it in the README.

AI agents never run state-changing git commands (commit, push, pull, merge, rebase, branch, PR, and similar) without a direct order from the user; see `ai/core/coding-agent-rules.md`, Git operations.

## Profiles

### Simple flow (default for small teams and personal projects)

- **Work branches:** `release/<task-number-or-feature>` (for example `release/PAY-123-refresh-token-rotation` or `release/checkout-redesign`); optionally `task/<task>` for work that must not ship yet.
- **Release detection:** only branches with the `release/` prefix are treated as releasable by CI/CD; every other prefix is an in-progress task branch.
- **Merges:** work branch opened as PR directly to `master`; squash merge with the PR title (prefix `feat:` / `fix:` / `chore:` / `version:` / `breaking:`). Releases are tags on `master` (`vX.Y.Z`).

This is the recommended default when there is a single release stream: type prefixes like `feat/`, `fix/`, `chore/` add little value if everything can ship, and `release/` gives a single unambiguous pipeline rule.

### Full Git Flow (larger teams / scheduled releases)

- **Long-lived branches:**

| Branch | Purpose | Rules |
|---|---|---|
| `master` | Production-ready code | Protected; receives merges only from `release/*` and `hotfix/*`; every merge is tagged `vX.Y.Z` |
| `develop` | Integration branch for the next release | Protected; receives `feat/*`, `fix/*`, `chore/*`, `task/*`, `refactor/*`, `docs/*`, and back-merges from `release/*` and `hotfix/*` |

- **Short-lived branches:**

| Branch | Created from | Merges into | Use for |
|---|---|---|---|
| `task/<KEY>-<short-title>` | `develop` | `develop` | Generic in-progress task |
| `feat/<KEY>-<short-title>` | `develop` | `develop` | New capability |
| `fix/<KEY>-<short-title>` | `develop` | `develop` | Non-urgent defect fix |
| `chore/<KEY>-<short-title>` | `develop` | `develop` | Maintenance, dependencies, tooling |
| `refactor/<KEY>-<short-title>` | `develop` | `develop` | Behavior-preserving restructuring |
| `docs/<KEY>-<short-title>` | `develop` | `develop` | Documentation-only changes |
| `spike/<KEY>-<short-title>` | `develop` | none (archive/close) | Timeboxed investigation |
| `release/<X.Y.Z>` | `develop` | `master` and `develop` | Stabilize a release (only `release/*` is a release branch) |
| `hotfix/<KEY>-<short-title>` | `master` | `master` and `develop` | Urgent production fix |

## Common branch rules

- Every branch starts with `<prefix>/`: `release/`, `task/`, `feat/`, `fix/`, `chore/`, `hotfix/`, `docs/`, `refactor/`, `spike/`.
- Branch names: `<prefix>/<KEY>-<short-kebab-title>` or `<prefix>/<feature-name>`; lowercase kebab-case description, no spaces/accents, uppercase task keys allowed (`PAY-123`).
- Only branches prefixed with `release/` are considered release branches by pipelines; all other prefixes are work in progress.
- Create the branch when work starts; keep it short-lived (target: ≤ 3 days, never more than one sprint).
- Never commit directly to `master` or `develop`.
- Never force-push shared branches (`master`, `develop`, `release/*`, branches with open PRs reviewed by others).

## Feature lifecycle (full Git Flow)

1. Update local `develop` and create `feat/<KEY>-<short-title>` (or `fix/`, `chore/`, `task/`) from it.
2. Commit in small Conventional Commits with prefixes `feat:`, `fix:`, `chore:`, `version:`, `breaking:` (plus extended types) and a `Refs: <KEY>` trailer.
3. Keep the branch current:
   - private branch: rebase on `develop` (`git fetch origin && git rebase origin/develop`);
   - shared branch: merge `develop` into it to avoid rewriting history.
4. Open a Pull Request following `governance/workflows/pull-requests.md`; the PR title starts with the same prefix as the commits (`feat:`, `fix:`, `chore:`, `version:`, `breaking:`).
5. Resolve review comments and keep quality checks green.
6. Squash-merge into `develop` using the PR title (Conventional Commit prefix + summary + task key).
7. Delete the source branch after merge.

Simple-flow projects follow the same lifecycle, replacing `develop` with `master` and starting the branch as `release/<task-or-feature>`.

## Conflict resolution

- Resolve conflicts locally on the work branch, never on `develop` or `master`.
- Understand both sides before choosing; never blindly accept "ours" or "theirs".
- Re-run lint, build, and tests after resolving conflicts.
- If a conflict requires design changes, comment on the PR and request review again.

## Release and hotfix flow

Full Git Flow:

```text
develop ──► release/X.Y.Z ──► master (tag vX.Y.Z) ──► back-merge into develop
master ──► hotfix/<KEY>-<title> ──► master (tag vX.Y.(Z+1)) ──► back-merge into develop
```

Simple flow:

```text
master ──► release/<task-or-feature> ──► master (squash merge, tag vX.Y.Z when releasing)
master ──► hotfix/<KEY>-<title> ──► master (tag vX.Y.(Z+1))
```

- In full Git Flow, only release-blocking fixes go into `release/*`; no new features.
- Hotfixes are for production incidents and must be back-merged to `develop` when `develop` exists.
- See `governance/workflows/release-management.md` for tagging and changelog rules.
