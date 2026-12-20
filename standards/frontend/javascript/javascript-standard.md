# JavaScript Standard

Mandatory style is enforced by `@phscezario/eslint-config/base`. This document explains the rules and the non-formatting conventions.

## Formatting (MUST)

- **Indentation:** 2 spaces, no tabs. LF line endings, newline at end of file, no trailing spaces.
- **Statements:** semicolons always; one statement per line.
- **Strings:** single quotes for plain strings. Use **backticks** for strings containing an apostrophe or interpolation (`don't` -> `` `don't` ``), never escape the apostrophe and never switch to double quotes. Double quotes only in JSX/HTML attributes and JSON.
- **Braces:** mandatory for every `if`, `else`, `for`, `while`, `do`, and for every arrow function body — including single statements. `arrow-body-style: always`.
- **Stroustrup brace style:** opening brace stays on the header line; `else`, `else if`, `catch`, and `finally` start on a new line after `}`. Never `} else {`.

```js
if (isExpired(token)) {
  return refresh();
}
else if (hasCachedSession()) {
  return cachedSession;
}
else {
  throw new Error(`Missing session for user ${userId}`);
}

const activeUsers = users.filter((user) => {
  return user.isActive;
});
```

- **Spacing:** one space around operators and after keywords; spaces inside `{ }` braces on a single line (`{ id: 1 }`); no spaces inside `[ ]` or `( )` (`[1, 2]`); no padding blank lines inside blocks; trailing commas in multiline lists; arrow params always parenthesized.
- **Line length:** soft limit 120 characters (warning). Long strings/templates/URLs are exempt.
- **Comments:** space after `//` and `/*`; avoid them; when needed, explain *why*, in English.

## Language conventions (MUST)

- `const` by default, `let` when reassignment is needed; never `var`.
- Strict equality (`===` / `!==`); no implicit coercion tricks.
- `no-debugger`; `console.*` only where intentional (warning).
- Object shorthand when property name equals variable name.
- Named exports preferred for libraries and shared modules; default exports only when the framework/module requires or a file has one obvious main export (common in React components).
- Modules: ESM (`import`/`export`). Use `node:` prefix for Node built-ins in Node code.
- Async: `async`/`await` over raw promise chains; handle rejections; never swallow errors in empty `catch`.
- Errors: throw `Error` (or subclasses) with messages that include context but no secrets.
- Naming: `camelCase` variables/functions, `PascalCase` classes/components/constructors, `UPPER_SNAKE_CASE` module-level constants, `is`/`has`/`can` for booleans.

## Project config

```bash
npm install --save-dev eslint @phscezario/eslint-config
```

```js
import base from '@phscezario/eslint-config/base';
import browser from '@phscezario/eslint-config/browser';

export default [...base, ...browser];
```

Quality commands: `npx eslint .`, `npm test`. Do not run Prettier on JS/TS; see `frontend/shared/formatting-and-tooling.md`.
