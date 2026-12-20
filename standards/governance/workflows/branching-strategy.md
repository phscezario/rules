# Branching Strategy

Branch names carry the **type prefix** of the work, the task key/number (when one exists), and a short description. Only `release/*` branches are treated as release branches; every other prefix is an in-progress task branch.

## Format

```text
<prefix>/<task-key-or-number>-<short-kebab-title>
<prefix>/<feature-name>
```

- `<prefix>`: one of the prefixes listed below, followed by `/`.
- Task key/number is optional when there is no task: lowercase kebab-case description only (`chore/update-dependencies`).
- Short title: 2–5 words, lowercase kebab-case, no spaces or accents; uppercase task keys are allowed (`PAY-123`).
- Full Git Flow release branches use SemVer only: `release/1.4.0`.

## Main branch name

- The main branch **MUST** be named `master`, never `main`, in every repository.
- Create repositories with `git init -b master` (or set it once: `git config --global init.defaultBranch master`) and set `master` as the default branch on the Git host.
- Pipelines, branch protection, and scripts **MUST** reference `master`.
- If an existing repository uses `main`, raise it and rename only with the owner's approval; renaming affects open PRs, pipelines, and clones.

## Choosing the workflow profile

| Context | Work branches | Release branch | Merge target |
|---|---|---|---|
| **Small team / simple flow** (default for personal projects) | `release/<task-or-feature>` for every work item (optionally `task/<task>` for work that must not ship yet) | `release/*` itself | `master` |
| **Larger team / full Git Flow** | `feat/<task>`, `fix/<task>`, `chore/<task>`, `task/<task>`, `refactor/<task>`, `docs/<task>` | `release/<X.Y.Z>` only, for stabilization | work → `develop`; release → `master` (and back-merge) + `develop` |

- **Small teams:** start every branch as `release/<task-number-or-feature>` (for example `release/PAY-123-refresh-token-rotation`). The extra type prefixes become irrelevant, and `release/*` gives CI/CD one unambiguous rule: only branches with this prefix are releasable.
- **Larger teams:** keep `feat/`, `fix/`, `chore/`, `task/`, etc. for in-progress work and reserve `release/` for the release stabilization branch. This keeps the release boundary explicit and lets pipelines target `release/*` without ambiguity.

## Prefixes

| Prefix | Use for | Model |
|---|---|---|
| `release` | Work branch `release/<task-number-or-feature>` (simple flow) or stabilization `release/<X.Y.Z>` (full Git Flow) | Both |
| `task` | Generic in-progress task branch: `task/<KEY>-<short-title>` or `task/<number>-<short-title>` | Both |
| `feat` | New capability | Full Git Flow |
| `fix` | Non-urgent defect fix | Full Git Flow |
| `chore` | Maintenance, dependencies, tooling | Full Git Flow |
| `hotfix` | Urgent production fix branched from `master` | Both (production incidents) |
| `docs` | Documentation-only change | Full Git Flow |
| `refactor` | Behavior-preserving restructuring | Full Git Flow |
| `spike` | Timeboxed investigation (no merge to long-lived branches) | Both |

## Examples

| Good | Bad | Why |
|---|---|---|
| `release/PAY-123-refresh-token-rotation` | `PAY-123` | Missing prefix and description |
| `release/123-checkout-redesign` | `release/final` | No task number/feature meaning |
| `release/checkout-redesign` | `new-feature` | Missing prefix |
| `task/PAY-201-duplicate-capture-retry` | `task/fix` | Vague |
| `feat/PAY-210-pix-refund` | `feature/new-feature` | Non-standard prefix (`feat` is the prefix) |
| `fix/PAY-201-duplicate-capture` | `fix/bug` | Vague |
| `chore/update-dependencies` | `hotfix_paulo` | Wrong format, personal name |
| `release/2.1.0` (full Git Flow) | `release/v2.1` | Must be SemVer in full Git Flow |
| `hotfix/PAY-310-null-profile` | `urgent` | Missing prefix and key |

## Branch lifecycle

1. Branch from the target: `master` in the simple flow, `develop` in full Git Flow (or `master` for `hotfix/*`).
2. One task = one branch = one PR. If the work grows beyond the task, split it and link tasks with `blocks` / `is blocked by`.
3. Update from the target branch at least daily while the PR is open: rebase for private branches, merge for shared branches.
4. Never commit directly to `master`/`develop`; only `release/*` and `hotfix/*` merge into `master`.
5. Never force-push shared branches (`master`, `develop`, `release/*`, or branches with open PRs reviewed by others).
6. Delete the branch after merge.

## Merging

| Source → target | Strategy | Notes |
|---|---|---|
| Work branches (`release/*` in simple flow, `feat/*`, `fix/*`, `chore/*`, `task/*`, `refactor/*`, `docs/*`) → `master` (simple) or `develop` (Git Flow) | Squash merge | PR title (with its `feat:` / `fix:` / `chore:` / `version:` / `breaking:` prefix) becomes the commit |
| `release/<X.Y.Z>` → `master` (full Git Flow) | Merge commit (no squash) | Tag `vX.Y.Z` on `master` |
| `release/*` → `develop` (back-merge) | Merge commit | After release |
| `hotfix/*` → `master` | Squash or merge commit | Tag `vX.Y.(Z+1)`; back-merge into `develop` |

Requirements before merging: approved PR, all checks green, no unresolved conversations, task acceptance criteria verified.

## Repository settings (GitHub)

- Protect `master` and `develop`: require PR, require status checks, require at least 1 approval, dismiss stale approvals on new commits, require conversation resolution, block force pushes and deletions.
- Only `release/*` and `hotfix/*` are allowed to target `master`; in the simple flow the work branch itself uses the `release/` prefix.
- Enable automatic deletion of head branches after merge.
- Require signed commits and/or verified tags when the organization supports it.

## Choosing the model

| Context | Model |
|---|---|
| Personal projects / small team, continuous delivery | Simple flow: `release/<task-or-feature>` branches from `master`, tagged releases on `master` |
| Product with scheduled releases or multiple teams | Full Git Flow: `master` + `develop` + `feat/`/`fix/`/`chore/`/`task/` + `release/<X.Y.Z>` |
| Library / package | Simple flow; SemVer tags and changelog on every release |
