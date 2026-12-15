# @phscezario/prettier-config

Personal Prettier config for **HTML, CSS, JSON, Markdown and YAML only**.

> Prettier must not format JS/TS/JSX/TSX in projects using `@phscezario/eslint-config`: it always rewrites `else` to the same line as `}`. Use ESLint Stylistic (`eslint --fix`) for JS/TS.

## Install

```bash
npm install --save-dev prettier @phscezario/prettier-config
```

## Usage

`package.json`:

```json
{
  "prettier": "@phscezario/prettier-config"
}
```

`.prettierignore` (required):

```gitignore
# JS/TS is formatted by ESLint Stylistic (@phscezario/eslint-config)
*.js
*.jsx
*.mjs
*.cjs
*.ts
*.tsx
*.mts
*.cts

# Generated / dependencies
node_modules/
dist/
coverage/
```

## Options

`printWidth: 100`, `tabWidth: 2`, `singleQuote: true` (HTML attributes stay double-quoted), `trailingComma: "all"`, `semi: true`, `endOfLine: "lf"`.
