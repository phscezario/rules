# AI Domain Rules — Frontend

Applies to JavaScript, TypeScript, React, Angular, and Vue projects.

## Must

- Follow `frontend/javascript/`, `frontend/typescript/`, and the framework folder standards.
- Formatting: 2 spaces, semicolons, single quotes, backticks for apostrophes/interpolation, double quotes only in JSX/HTML attributes, braces always, `else` on a new line.
- Use the feature-based structure (`frontend/shared/feature-based-architecture.md`); import other features only through their `index.ts`.
- TypeScript strict mode; no `any`; validate external data at boundaries (API responses, storage, URL params).
- Handle loading, empty, error, and success states explicitly.
- Keep components small and focused; separate UI from data fetching and business rules.
- Use accessible HTML (semantic elements, labels, keyboard navigation, alt text).
- Run ESLint (`eslint .`) and tests; do not run Prettier on JS/TS.
- Do not add dependencies without justification (size, maintenance, security).
- Keep the standard commands: `dev`, `staging`, `build`, `build:staging`, `build:production`; see `governance/workflows/local-development.md`.
- Log failures and critical journeys through `shared/logging/` and the ingest endpoint (`governance/quality/logging-standard.md`); never `console.*`.

## Must not

- Use `innerHTML`/`dangerouslySetInnerHTML` with untrusted input.
- Store tokens or sensitive data in `localStorage` without explicit requirement.
- Disable lint rules to silence errors.
- Fetch data directly inside presentational components when a service/hook layer exists.

## Quality commands (typical)

```bash
npm run lint
npm run test
npm run build
```
