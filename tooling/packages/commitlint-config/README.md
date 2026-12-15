# @phscezario/commitlint-config

Personal commitlint config: Conventional Commits, types `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`, header up to 100 characters.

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

## Jira linkage

Include the issue key in the commit trailer:

```text
feat(payments): prevent duplicate capture on retry

Refs: PAY-123
```
