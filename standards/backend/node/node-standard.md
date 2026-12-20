# Node Backend Standard

Extends the JavaScript and TypeScript standards (`frontend/javascript/javascript-standard.md`, `frontend/typescript/typescript-standard.md`). Package tooling: npm, pnpm, yarn, or bun — commit the matching lockfile and never mix package managers.

## Tooling

```bash
npm install --save-dev eslint typescript @phscezario/eslint-config
```

```js
import base from '@phscezario/eslint-config/base';
import typescript from '@phscezario/eslint-config/typescript';
import node from '@phscezario/eslint-config/node';

export default [...base, ...typescript, ...node];
```

`@phscezario/eslint-config/node` enables Node globals and Node-specific rules. TypeScript is strongly recommended for backends; plain JavaScript projects use `base` + `node` (never `/browser` in backend code).

## Runtime and package baseline (MUST)

- Pin the Node version (`.nvmrc` / `.node-version` and `engines.node` in `package.json`, e.g. `>=20.19`).
- ESM (`"type": "module"`) for new projects; use `node:` prefix for built-ins (`node:crypto`, `node:fs/promises`).
- Commit the lockfile; CI uses `npm ci` (or `pnpm install --frozen-lockfile`).
- Separate `dependencies`/`devDependencies`; no unused packages; review new dependencies (maintenance, license, security, transitive weight).
- Use `dotenv` only in local development; production config comes from environment/secret manager. Validate config at startup (schema) and fail fast if missing.
- Expose `dev` and `staging` scripts that run natively with the matching `.env` file; see `governance/workflows/local-development.md`.

## Project structure (MUST)

Hexagonal, one folder per module (bounded context), dependencies pointing inward. Concepts: `governance/architecture/domain-driven-design.md`.

```text
src/
  server.ts                  # composition root: wire adapters, start HTTP server
  config/                    # validated configuration
  modules/<module>/
    domain/                  # no framework imports
      entities/
      value-objects/
      enums/
      rules/                 # calculations, policies, automatic rules
    application/
      abstractions/          # ports implemented by infrastructure
      models/                # inputs and outputs of the use cases
      services/              # use cases
    infrastructure/
      persistence/           # repositories
      clients/               # external systems
      background/            # scheduled and recurring routines
    http/
      endpoints/             # parse, validate, call service, map response
      models/                # what enters and leaves through the route
    consumers/               # message handlers, when the module has them
    index.ts                 # public surface of the module
  shared/                    # errors, logger, db client, middleware
  db/migrations/
tests/
  unit/
  integration/
```

- `domain` imports nothing from other layers; `application` imports only `domain`; `infrastructure`, `http`, and `consumers` depend on `application`.
- No business rules in endpoints or repositories; data access uses parameterized queries.
- Modules talk to each other only through `index.ts`.
- Every file lives in the folder for its role; nothing sits loose at the module root except `index.ts`. This applies even when the folder has a single file.
- Create a folder only when it has a file.

## TypeScript and validation (MUST)

- `strict: true`, no `any`; `unknown` for external input.
- Validate all request input (params, query, body, headers) and external responses with schema validation (Zod/Valibot/TypeBox) at the boundary; reject unknown/invalid payloads with `400` and safe details.
- Type the framework consistently; avoid `as` casts on request data.

## HTTP APIs (MUST)

- Framework: Fastify (default for new APIs), Express, or NestJS when the team uses it — be consistent within a project.
- Consistent error contract (Problem Details or `{ error: { code, message, details } }`); map domain errors to status codes centrally; never leak stack traces in production.
- Explicit authN/authZ on every route (policies/hooks/guards + resource ownership checks); rate limiting on public endpoints; security headers (`helmet`); strict CORS allow-list.
- Payload size limits, timeouts on all outbound HTTP calls, request IDs/correlation in logs.
- Endpoints versioned (`/v1/...`); OpenAPI schema kept current when applicable.

## Persistence (MUST)

- Parameterized queries/ORM binding only; never concatenate SQL or execute shell commands with input.
- Migrations committed and reviewed; no schema sync in production (`synchronize: false`).
- Apply migrations automatically in development (`predev`) and hosted staging (deploy step); explicit pipeline step in production. See `governance/workflows/local-development.md`.
- Connection pool configured; transactions scoped to the use case; avoid N+1 queries (ORM eager loading/dataloader/joins).
- Store secrets hashed (argon2/bcrypt); never log sensitive fields.

## Async, errors, and shutdown (MUST)

- Handle unhandled rejections and uncaught exceptions (log + exit non-zero); never swallow promise rejections.
- Central error handler middleware; operational vs. programming errors distinguished.
- Graceful shutdown on SIGTERM/SIGINT: stop accepting connections, finish in-flight work, close pools with a timeout.
- Background jobs/queues: idempotent consumers, retry with backoff, dead-letter handling.

## Logging and observability (MUST)

- Structured JSON logs (`pino` or similar) with level, timestamp, request/service context, correlation ID; no `console.log` in application code.
- Redact tokens, cookies, authorization headers, passwords, personal data.
- Expose health/readiness endpoints; metrics/tracing (OpenTelemetry) for critical flows when the platform provides it.

## Security (MUST)

- No secrets in code, logs, or client bundles; secrets via environment/secret manager/OIDC.
- CSRF protection for cookie sessions; `SameSite` cookies; short-lived tokens.
- SSRF protection for user-supplied URLs (allow-list); upload validation (type, size, storage isolation).
- Dependency and container scanning in CI; `npm audit` reviewed.

## Tests (MUST)

- Vitest or `node:test` for unit tests; Supertest/undici for HTTP integration; Testcontainers for real databases/brokers.
- Test happy path, validation failures, authorization denials, conflicts, and dependency failures.
- Mock external HTTP at the network boundary (MSW/nock) or with injected clients; no real network in tests.

## Quality gate

```bash
npm run lint
npm run format:check
npx tsc --noEmit
npm test
npm run build
```
