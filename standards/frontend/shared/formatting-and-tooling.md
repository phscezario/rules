# Frontend Shared — Formatting and Tooling

## Division of responsibilities

| Tool | Owns | Never touches |
|---|---|---|
| **ESLint** + `@phscezario/eslint-config` (Stylistic + custom rule) | JS, JSX, MJS, CJS, TS, TSX, MTS, CTS, Vue `<script>`, Angular TS | CSS/HTML formatting, Markdown, YAML |
| **Prettier** + `@phscezario/prettier-config` | HTML, CSS/SCSS/LESS, JSON, Markdown, YAML | **JS/TS** (excluded via `.prettierignore`) |
| **Stylelint** + `@phscezario/stylelint-config` | CSS/SCSS | JS/TS |
| **commitlint** + `@phscezario/commitlint-config` | Commit messages | Code |

**Why Prettier never formats JS/TS:** Prettier rewrites Stroustrup style (`}\nelse {`) into `} else {` and normalizes quotes, fighting ESLint Stylistic. In this playbook ESLint is the single source of truth for JS/TS layout and quotes.

## `.prettierignore` (mandatory in every JS/TS project)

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

# Dependencies and build output
node_modules/
dist/
build/
coverage/
.angular/
.next/
.nuxt/
```

`init-project` generates this file for every JS/TS project.

## JSON configs

### `prettier.config.cjs`

```js
module.exports = require('@phscezario/prettier-config');
```

### `stylelint.config.mjs`

```js
export default {
  extends: ['@phscezario/stylelint-config'],
};
```

### `commitlint.config.cjs`

```js
module.exports = {
  extends: ['@phscezario/commitlint-config'],
};
```

### `eslint.config.js`

```js
import base from '@phscezario/eslint-config/base';
import typescript from '@phscezario/eslint-config/typescript';
import react from '@phscezario/eslint-config/react';

export default [...base, ...typescript, ...react];
```

Available exports: `/base`, `/browser`, `/node`, `/typescript`, `/react`, `/vue`, `/angular` (named ESM array exports; import each with a default import).

## Install

```bash
npm install --save-dev eslint @phscezario/eslint-config typescript
npm install --save-dev prettier @phscezario/prettier-config stylelint @phscezario/stylelint-config
npm install --save-dev @commitlint/cli @phscezario/commitlint-config
```

Packages are npm-compatible (npm, pnpm, yarn, bun). Until published to npm, install from local paths or `npm pack` tarballs.

## Scripts

```json
{
  "scripts": {
    "lint": "eslint .",
    "lint:fix": "eslint . --fix",
    "format": "prettier --write .",
    "format:check": "prettier --check .",
    "stylelint": "stylelint \"src/**/*.{css,scss}\"",
    "quality": "npm run lint && npm run format:check && npm test"
  }
}
```

Every web project also has `dev`, `staging`, `build`, `build:staging`, and `build:production`; see `governance/workflows/local-development.md`.

## Formatting cheat sheet

### JavaScript / TypeScript

```js
if (isValid(order)) {
  process(order);
}
else if (isPending(order)) {
  queue(order);
}
else {
  reject(order, `Invalid order ${order.id}`);
}

const total = items.reduce((sum, item) => {
  return sum + item.price;
}, 0);

const message = `User ${user.name} can't access this page`;
const empty = { id: null };
const list = [1, 2, 3];
```

### Not allowed

```js
if (isValid(order)) process(order); // missing braces
if (isValid(order)) {
  process(order);
} else { // `} else {` forbidden
  reject(order);
}
const total = items.reduce((sum, item) => sum + item.price, 0); // expression arrow
const label = 'Don\'t do this'; // escaped apostrophe
const label2 = "Don't do this"; // double quotes in JS
const label3 = `plain`; // unnecessary backticks -> 'plain'
```
