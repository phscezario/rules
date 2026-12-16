# Commit Conventions

All commits follow **Conventional Commits** with a mandatory prefix, enforced by `@phscezario/commitlint-config` through commitlint and git hooks.

## Format

```text
<type>(<scope>): <subject>

<body>

<footer>
```

- **type** (required): the commit prefix. Core prefixes: `feat`, `fix`, `chore`, `version`, `breaking`. Extended prefixes: `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `revert`.
- **scope** (optional but recommended): affected module/bounded context, lowercase (`auth`, `payments`, `api`, `deps`).
- **subject**: imperative, lowercase, no trailing period, ≤ 72 characters ideally (hard limit 100 with scope).
- **body** (optional): what changed and **why**, wrapped at 120 characters.
- **footer** (optional): task references and breaking-change details.

PR titles use the **same header format** — see `governance/workflows/pull-requests.md`.

## Types

| Type | Use for |
|---|---|
| `feat` | New capability visible to users or consumers (MINOR version) |
| `fix` | Bug fix (PATCH version) |
| `chore` | Maintenance that does not fit the other types (dependencies, tooling, config) |
| `version` | Version bump, release metadata, changelog or version file updates (for example `version(release): bump to 1.4.0`) |
| `breaking` | Breaking change to a public contract/API/behavior (MAJOR version); explain the migration in a `BREAKING CHANGE:` footer |
| `docs` | Documentation only |
| `style` | Formatting only — no behavior change |
| `refactor` | Code restructuring without behavior change |
| `perf` | Performance improvement |
| `test` | Adding or fixing tests only |
| `build` | Build system, packaging |
| `ci` | CI/CD configuration |
| `revert` | Reverting a previous commit |

Breaking changes: prefer the `breaking` prefix (`breaking(api): remove v1 endpoints`) and add a `BREAKING CHANGE:` footer describing the migration. The Conventional Commits `!` form (`feat(api)!: remove v1 endpoints`) is still accepted by commitlint for interoperability, but the playbook default is `breaking:`.

## Branch, commit, and PR alignment

The prefix travels with the work from branch to PR to commit:

| Artifact | Format | Example |
|---|---|---|
| Branch (simple flow) | `release/<KEY>-<short-title>` | `release/PAY-123-refresh-token-rotation` |
| Branch (full Git Flow) | `<type>/<KEY>-<short-title>` (`feat`, `fix`, `chore`, `task`, ...) | `feat/PAY-123-refresh-token-rotation` |
| Commit | `<type>(<scope>): <subject>` + `Refs: <KEY>` | `feat(auth): rotate refresh token on use` |
| PR title | `<type>(<scope>): <summary> (<KEY>)` | `feat(auth): rotate refresh token on use (PAY-123)` |

Rules:

- Only `release/*` branches are treated as release branches; other prefixes are ongoing task branches.
- The commit/PR prefix describes the **outcome** of the change, even if the branch uses `release/` or `task/`.
- Use the same prefix in the PR title and in the squash commit (the squash commit uses the PR title).

## Task linkage (Jira)

Every commit that belongs to a task must reference its key in a trailer:

```text
feat(payments): prevent duplicate capture on retry

Store the idempotency key with the capture attempt and replay the
original response when the same key is received again.

Refs: PAY-123
```

- Use `Refs: <KEY>` for work in progress and normal commits.
- Use `Closes: <KEY>` only when the merge should close the task.
- Multiple keys: `Refs: PAY-123, PAY-124`.

## Examples

| Good | Bad |
|---|---|
| `feat(auth): implement refresh token rotation` | `Added refresh token stuff` |
| `fix(payment): prevent duplicate transactions` | `fix bug` |
| `chore(deps): update dependencies` | `update` |
| `version(release): bump version to 1.4.0` | `release 1.4.0` |
| `breaking(api): remove v1 capture endpoint` | `remove stuff` |
| `refactor(user): simplify validation logic` | `refactor` |
| `test(order): add integration tests for checkout` | `tests` |
| `docs(api): update authentication documentation` | `update readme` |

## Atomic commits

- One logical change per commit; each commit should build and pass tests.
- Do not mix formatting/refactor with behavior changes in the same commit.
- Do not commit generated files, secrets, or local environment files.

## Verification

```bash
npx commitlint --edit .git/COMMIT_EDITMSG
echo "feat(api): add payment capture endpoint (PAY-123)" | npx commitlint
echo "breaking(api): remove v1 endpoints (PAY-123)" | npx commitlint
```

Commitlint runs automatically via the `commit-msg` git hook (`tooling/hooks/lefthook.yml`). The same config validates PR titles in CI.
