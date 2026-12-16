# @phscezario/commitlint-config

Personal commitlint config: Conventional Commits with mandatory prefixes, header up to 100 characters.

Core prefixes: `feat`, `fix`, `chore`, `version`, `breaking`. Extended prefixes: `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `revert`.

## Install

```bash
npm install --save-dev @commitlint/cli @phscezario/commitlint-config
```

## Usage

`commitlint.config.cjs`:

```js
module.exports = {
  extends: ['@phscezario/commitlint-config'],
};
```

## Prefix semantics

| Prefix | Use for |
|---|---|
| `feat` | New capability (MINOR version) |
| `fix` | Bug fix (PATCH version) |
| `chore` | Maintenance, dependencies, tooling |
| `version` | Version bump, release metadata, changelog (`version(release): bump to 1.4.0`) |
| `breaking` | Breaking public contract change (MAJOR version) with a `BREAKING CHANGE:` footer |
| `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `revert` | Extended Conventional Commit types |

## Branch, commit, and PR alignment

- Branch: `release/<KEY>-<short-title>` (simple flow) or `feat/`, `fix/`, `chore/`, `task/<KEY>-<short-title>` (full Git Flow). Only `release/*` is a release branch prefix.
- Commit: `<type>(<scope>): <subject>` plus a `Refs: <KEY>` trailer.
- PR title: `<type>(<scope>): <summary> (<KEY>)` — the same prefix as commits, validated by this config.

## Jira linkage

Include the issue key in the commit trailer:

```text
feat(payments): prevent duplicate capture on retry (PAY-123)

Refs: PAY-123
```

## Validate a PR title

```bash
echo "feat(payments): prevent duplicate capture on retry (PAY-123)" | npx commitlint
echo "breaking(api): remove v1 capture endpoint (PAY-123)" | npx commitlint
```
