# Commit Conventions

All commits follow **Conventional Commits**, enforced by `@phscezario/commitlint-config` through commitlint and git hooks.

## Format

```text
<type>(<scope>): <subject>

<body>

<footer>
```

- **type** (required): `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`.
- **scope** (optional but recommended): affected module/bounded context, lowercase (`auth`, `payments`, `api`, `deps`).
- **subject**: imperative, lowercase, no trailing period, ≤ 72 characters ideally (hard limit 100 with scope).
- **body** (optional): what changed and **why**, wrapped at 120 characters.
- **footer** (optional): task references and breaking changes.

## Types

| Type | Use for |
|---|---|
| `feat` | New capability visible to users or consumers (MINOR version) |
| `fix` | Bug fix (PATCH version) |
| `docs` | Documentation only |
| `style` | Formatting only — no behavior change |
| `refactor` | Code restructuring without behavior change |
| `perf` | Performance improvement |
| `test` | Adding or fixing tests only |
| `build` | Build system, dependencies, packaging |
| `ci` | CI/CD configuration |
| `chore` | Maintenance that does not fit the above |
| `revert` | Reverting a previous commit |

Breaking changes: add `!` after type/scope (`feat(api)!: remove v1 endpoints`) and a `BREAKING CHANGE:` footer describing the migration (MAJOR version).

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
| `refactor(user): simplify validation logic` | `refactor` |
| `test(order): add integration tests for checkout` | `tests` |
| `docs(api): update authentication documentation` | `update readme` |
| `chore(deps): update dependencies` | `update` |

## Atomic commits

- One logical change per commit; each commit should build and pass tests.
- Do not mix formatting/refactor with behavior changes in the same commit.
- Do not commit generated files, secrets, or local environment files.

## Verification

```bash
npx commitlint --edit .git/COMMIT_EDITMSG
echo "feat(api): add payment capture endpoint" | npx commitlint
```

Commitlint runs automatically via the `commit-msg` git hook (`tooling/hooks/lefthook.yml`).
