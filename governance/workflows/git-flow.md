# Git Flow

Branch model and lifecycle rules for projects using the playbook.

## Long-lived branches

| Branch | Purpose | Rules |
|---|---|---|
| `main` | Production-ready code | Protected; only receives merges from `release/*` and `hotfix/*`; every merge is tagged `vX.Y.Z` |
| `develop` | Integration branch for the next release | Protected; receives `feature/*`, `fix/*`, `chore/*`, and back-merges from `release/*` and `hotfix/*` |

Small projects (single release stream) may work with `main` + short-lived branches only, but must keep `main` protected and releasable. Choose one model per repository and document it in the README.

## Short-lived branches

| Branch | Created from | Merges into | Use for |
|---|---|---|---|
| `feature/<KEY>-<short-title>` | `develop` | `develop` | New capability |
| `fix/<KEY>-<short-title>` | `develop` | `develop` | Non-urgent defect fix |
| `chore/<KEY>-<short-title>` | `develop` | `develop` | Maintenance, dependencies, tooling |
| `refactor/<KEY>-<short-title>` | `develop` | `develop` | Behavior-preserving restructuring |
| `docs/<KEY>-<short-title>` | `develop` | `develop` | Documentation-only changes |
| `spike/<KEY>-<short-title>` | `develop` | none (archive/close) | Timeboxed investigation |
| `release/<X.Y.Z>` | `develop` | `main` and `develop` | Stabilize a release |
| `hotfix/<KEY>-<short-title>` | `main` | `main` and `develop` | Urgent production fix |

Rules:

- Branch names: lowercase kebab-case, no spaces/accents, include the task key when one exists.
- Create the branch when work starts; keep it short-lived (target: ≤ 3 days, never more than one sprint).
- Never commit directly to `main` or `develop`.
- Never force-push shared branches (`main`, `develop`, `release/*`, or branches with open PRs reviewed by others).

## Feature lifecycle

1. Update local `develop` and create the branch from it.
2. Commit in small Conventional Commits with `Refs: <KEY>`.
3. Keep the branch current:
   - private branch: rebase on `develop` (`git fetch origin && git rebase origin/develop`);
   - shared branch: merge `develop` into it to avoid rewriting history.
4. Open a Pull Request early (draft allowed) following `governance/workflows/pull-requests.md`.
5. Resolve review comments and keep quality checks green.
6. Squash-merge into `develop` using the PR title (Conventional Commit + task key).
7. Delete the source branch after merge.

## Conflict resolution

- Resolve conflicts locally on the feature branch, never on `develop`.
- Understand both sides before choosing; never blindly accept "ours" or "theirs".
- Re-run lint, build, and tests after resolving conflicts.
- If a conflict requires design changes, comment on the PR and request review again.

## Release and hotfix flow

```text
develop ──► release/X.Y.Z ──► main (tag vX.Y.Z) ──► back-merge into develop
main ──► hotfix/<KEY>-<title> ──► main (tag vX.Y.(Z+1)) ──► back-merge into develop
```

- Only release-blocking fixes go into `release/*`; no new features.
- Hotfixes are for production incidents and must be back-merged to `develop` immediately.
- See `governance/workflows/release-management.md` for tagging and changelog rules.
