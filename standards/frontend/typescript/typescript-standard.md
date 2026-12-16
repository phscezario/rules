# TypeScript Standard

Extends `frontend/javascript/javascript-standard.md` with type-system rules enforced by `@phscezario/eslint-config/typescript`.

## Compiler settings (MUST)

`tsconfig.json` base used by projects:

```json
{
  "compilerOptions": {
    "target": "ES2022",
    "module": "ESNext",
    "moduleResolution": "Bundler",
    "strict": true,
    "noUncheckedIndexedAccess": true,
    "noImplicitOverride": true,
    "noFallthroughCasesInSwitch": true,
    "noUnusedLocals": true,
    "noUnusedParameters": true,
    "exactOptionalPropertyTypes": false,
    "verbatimModuleSyntax": true,
    "isolatedModules": true,
    "skipLibCheck": true
  }
}
```

- `strict` is mandatory. Do not weaken it per file with `@ts-ignore`/`@ts-expect-error` without a linked issue and justification; prefer `@ts-expect-error` with an explanation over `@ts-ignore`.

## Type rules (MUST)

- **No `any`.** Use `unknown` for untrusted/unresolved data and narrow it (type guards, schema validation). `@typescript-eslint/no-explicit-any` is an error.
- **Validate external data at boundaries** (HTTP responses, `localStorage`, URL params, `postMessage`, forms): use a schema validator (Zod/Valibot) or explicit type guards; do not cast with `as` to "make it compile".
- **Type-only imports:** `import type { User } from './user';` (enforced: consistent type imports).
- **Interfaces for object shapes that may be extended/implemented; `type` for unions, intersections, mapped/utility types.** Be consistent within a module.
- **Avoid `enum`:** prefer `as const` objects or string literal unions (`type Status = 'pending' | 'paid' | 'failed'`); enums emit runtime code and are awkward in unions.
- **Avoid non-null assertion `!`:** narrow with checks or throw explicitly.
- **Prefer `readonly` and `ReadonlyArray<T>`** for data that must not be mutated.
- **Discriminated unions** for state machines and results (`{ status: 'ok'; data: T } | { status: 'error'; error: E }`).
- **Return types on exported functions/public APIs** are explicit; internal callbacks may rely on inference.
- **Generics:** constrain them (`<T extends object>`), avoid single-letter names except `T`, `K`, `V`, `E` in obvious contexts.
- **No unused variables/parameters**; prefix intentionally unused params with `_`.
- **No barrel files by default** (they hurt tree-shaking and create cycles); import directly from the module.

## Error handling

- Model expected failures as typed results or domain errors; reserve exceptions for exceptional cases.
- In `catch (error)`, treat `error` as `unknown` and narrow before accessing properties.

## Async

- Prefer `async`/`await`; avoid floating promises (handle or `void` explicitly with justification).
- Type callbacks passed to array/event APIs; avoid `Function` type.

## Config

```bash
npm install --save-dev eslint typescript @phscezario/eslint-config
```

```js
import base from '@phscezario/eslint-config/base';
import typescript from '@phscezario/eslint-config/typescript';

export default [...base, ...typescript];
```

Run `npx tsc --noEmit` in the quality gate. ESLint does not replace type checking.
