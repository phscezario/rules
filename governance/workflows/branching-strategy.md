# Branching Strategy

## Naming convention

```text
<type>/<KEY>-<short-kebab-title>
```

- `<type>`: `feature`, `fix`, `hotfix`, `release`, `chore`, `refactor`, `docs`, `spike`.
- `<KEY>`: task key (Jira/GitHub/Linear), e.g. `PAY-123`. When there is no task key, omit it: `chore/update-dependencies`.
- `<short-kebab-title>`: 2–5 words, lowercase, hyphens, describing the outcome.
- `release/*` uses only the version: `release/1.4.0`.

| Good | Bad | Why |
|---|---|---|
| `feature/PAY-123-refresh-token-rotation` | `feature/new-feature` | No key, no meaning |
| `fix/PAY-201-duplicate-capture-retry` | `fix/bug` | Vague |
| `hotfix/PAY-310-null-customer-profile` | `hotfix_paulo` | Wrong format, personal name |
| `release/2.1.0` | `release/final` | Must be a SemVer version |

## When to create a branch

Create a branch as soon as you start changing code for a task. One task = one branch = one PR. If the work grows beyond the task, split it and open separate branches/PRs linked with `blocks` / `is blocked by`.

## Keeping branches current

- Update from `develop` at least daily while the PR is open.
- Rebase (`git rebase origin/develop`) for private branches; merge (`git merge origin/develop`) for shared branches.
- Never merge `develop` into `main` directly.

## Merging

| Source → target | Strategy | Notes |
|---|---|---|
| `feature/*`, `fix/*`, `chore/*`, `refactor/*`, `docs/*` → `develop` | Squash merge | PR title becomes the commit (Conventional Commit + key) |
| `release/*` → `main` | Merge commit (no squash) | Tag `vX.Y.Z` on `main` |
| `release/*` → `develop` | Merge commit | Back-merge after release |
| `hotfix/*` → `main` | Squash or merge commit | Tag `vX.Y.Z+1`; back-merge into `develop` |

Rules:

- Requirements before merging: approved PR, all checks green, no unresolved conversations, task acceptance criteria verified.
- Delete the branch after merge.
- Protected branches: no direct pushes, no force pushes, linear history enforced where the merge strategy allows.

## Repository settings (GitHub)

- Protect `main` and `develop`: require PR, require status checks, require at least 1 approval, dismiss stale approvals on new commits, require conversation resolution, block force pushes and deletions.
- Enable automatic deletion of head branches after merge.
- Require signed commits and/or verified tags when the organization supports it.

## Choosing the model

| Context | Model |
|---|---|
| Product with scheduled releases | Full Git Flow (`main` + `develop` + `release/*`) |
| Continuous delivery / small team | `main` + short-lived branches, release tags only |
| Library / package | `main` + short-lived branches; SemVer tags and changelog on every release |
