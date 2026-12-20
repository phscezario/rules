# React Standard

Extends `frontend/javascript/javascript-standard.md` and `frontend/typescript/typescript-standard.md`.

## Tooling

```bash
npm install --save-dev eslint typescript @phscezario/eslint-config
```

```js
import base from '@phscezario/eslint-config/base';
import typescript from '@phscezario/eslint-config/typescript';
import react from '@phscezario/eslint-config/react';

export default [...base, ...typescript, ...react];
```

The React config includes `eslint-plugin-react`, React Hooks, React refresh (when Vite), TypeScript and accessibility-friendly defaults. JS style applies: 2 spaces, braces mandatory on arrow functions, `else` on a new line. In JSX attributes use double quotes (`className="..."`); in JS/TS code use single quotes/backticks.

## Components (MUST)

- **Function components only**; no class components in new code.
- **One component per file**, named `PascalCase.tsx` matching the component; helpers/constants stay below or in a separate module.
- **Type props explicitly:** `type ButtonProps = { ... }` and `export function Button({ label }: ButtonProps) { ... }` (named export preferred). Avoid `React.FC` (no `children` included in older types, implicit typing quirks).
- **Keep components focused:** if a component renders multiple concerns or exceeds ~150 lines, extract child components or hooks.
- **Hooks rules:** only at top level, never inside conditionals/loops; exhaustive dependencies array must be complete or the reason documented. Custom hooks start with `use`.
- **No data fetching + heavy business logic in presentational components:** place in hooks/services (feature folder); presentational components receive data and callbacks via props.
- **State:** derive what can be derived; avoid redundant state and `useEffect` for derived values; keep state as close as possible to where it is used. Use `useReducer` for complex transitions.
- **Keys:** stable domain IDs, never array indexes for reorderable lists.

## Structure (MUST)

Feature-based, as defined in `frontend/shared/feature-based-architecture.md`:

```text
src/
  app/            # routing, providers, layout
  features/<feature>/
    pages/        # routed screens
    components/   # feature-local components
    hooks/        # state and behavior
    api/          # data access for the feature
    models/       # types, DTOs, view models
    index.ts      # public surface
  shared/         # ui/, api/, lib/ without business rules
```

- Absolute imports via path alias (`@/...`) across folders; relative imports inside the feature.

## UX and accessibility (MUST)

- Handle **loading**, **empty**, **error**, and **success** states explicitly.
- Semantic HTML and accessible components: labels tied to inputs, buttons are `<button>`, images have `alt`, interactive elements keyboard reachable.
- Never render untrusted HTML with `dangerouslySetInnerHTML`; sanitize if unavoidable.
- Provide error boundaries at route/section level for recoverable UI failures.
- Forms: validate on submit/blur, show field-level errors associated with inputs.

## Performance

- `React.memo`/`useMemo`/`useCallback` only when profiling or referential stability is required (list items, effect dependencies).
- Route-level code splitting with `React.lazy`/dynamic imports.
- Lists render with pagination/virtualization when large.

Accessibility and translations: `frontend/shared/accessibility-and-i18n.md`.

## Tests

Vitest + Testing Library; query by role/label/text as a user would; mock HTTP with MSW. Test behavior (rendered result, callbacks), not internal hook state. E2E critical flows with Playwright.
