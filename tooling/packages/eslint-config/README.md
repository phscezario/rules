# @phscezario/eslint-config

Personal ESLint flat config. Works with npm, pnpm, yarn, and bun.

## Install

```bash
npm install --save-dev eslint @phscezario/eslint-config
# TypeScript projects also need:
npm install --save-dev typescript
```

## Usage

`eslint.config.js` (ESM):

```js
import base from '@phscezario/eslint-config/base';
import typescript from '@phscezario/eslint-config/typescript';
import node from '@phscezario/eslint-config/node';

export default [...base, ...typescript, ...node];
```

Additional exports: `@phscezario/eslint-config/browser` (browser globals), `/node`, `/typescript`, `/react`, `/vue`, `/angular`.

## Rules

- 2-space indentation, LF line endings, no tabs.
- Semicolons always required.
- Single quotes for plain strings.
- Backticks when the string contains an apostrophe or interpolation (`don't` → `` `don't` ``); never escape the apostrophe and never fall back to double quotes.
- Double quotes only in JSX/HTML attributes and JSON.
- Braces are mandatory for every `if`/`else`/loop and for every arrow function body.
- Stroustrup brace style:

  ```js
  if (condition) {
    doSomething();
  }
  else if (other) {
    doOther();
  }
  else {
    doNothing();
  }
  ```

- `no-var`, `prefer-const`, `eqeqeq`, `no-debugger`.
- TypeScript: `no-explicit-any` (error), consistent type imports, no unused vars, strict recommended rules.

> Do not run Prettier on JS/TS in projects using this config: Prettier always rewrites `}\nelse {` to `} else {`. Prettier is reserved for HTML/CSS/JSON/Markdown/YAML (see `@phscezario/prettier-config` and `.prettierignore`).
