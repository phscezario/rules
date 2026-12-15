# @phscezario/stylelint-config

Personal Stylelint config for CSS/SCSS. Formatting is delegated to Prettier (`@phscezario/prettier-config`) when the project uses it.

## Install

```bash
npm install --save-dev stylelint @phscezario/stylelint-config
```

## Usage

`stylelint.config.mjs`:

```js
export default {
  extends: ['@phscezario/stylelint-config'],
};
```

Run: `npx stylelint "**/*.{css,scss}"`.
