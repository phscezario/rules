# Data and Messaging

## Database design (MUST)

- Every table has a primary key, and the database enforces what must always be true: `NOT NULL`, foreign keys, unique and check constraints. Application validation does not replace them.
- One naming convention per database. Units go in the name when the type does not show them (`timeout_seconds`).
- Store instants in UTC with a time zone aware type; store money in a decimal type with its currency.
- Index real query patterns, including foreign keys used in joins.
- Multi-tenant tables carry the tenant key in queries, unique constraints, and indexes. Isolation is enforced centrally (global filter or row-level security) and covered by a test that tries to cross tenants.
- Soft delete only with a business reason; it does not satisfy a personal data deletion request (see `governance/principles/privacy.md`).

## Migrations (MUST)

- Expand, migrate, contract: add the new shape, backfill and switch the code, then remove the old shape in a later release. The previous application version must keep working.
- Backfill large tables in batches, outside the schema migration. Never edit a migration already applied to a shared environment.
- When each environment migrates: `governance/workflows/local-development.md`.

## Transactions and concurrency (MUST)

- One use case, one transaction, one aggregate when possible. Never call an external service while holding a transaction open.
- Data that two users can edit needs optimistic concurrency: a version column checked on update, returning `409` or `412` instead of silently overwriting.
- In EF Core use `IsRowVersion()` or `IsConcurrencyToken()` and handle [`DbUpdateConcurrencyException`](https://learn.microsoft.com/en-us/ef/core/saving/concurrency).

## Events

| Type | Scope | Delivery |
|---|---|---|
| Domain event | Inside one bounded context | In process |
| Integration event | Between contexts or services | Asynchronous, through a broker, with a versioned contract |

Events are named in the past tense (`PaymentCaptured`) and carry an ID, an occurrence time, and a version. They do not expose entities or unnecessary personal data.

## Outbox (MUST when a change also publishes a message)

Saving to the database and then publishing can lose the event if the process fails in between. Write the event to an outbox table in the same transaction, and let a background process publish it ([reference](https://learn.microsoft.com/en-us/azure/architecture/databases/guide/transactional-outbox-cosmos)).

## Consumers (MUST)

- Assume at-least-once delivery: consumers are idempotent, recording processed message IDs or using naturally idempotent operations.
- Do not assume ordering unless the broker guarantees it for the chosen key.
- Retry transient failures with backoff and a limit, then move to a dead-letter queue that has an alert and a documented way to reprocess.

## Calls to other systems (MUST)

- Every call has a timeout. Retry only transient failures of idempotent operations, with exponential backoff and jitter, at a single layer.
- Use a circuit breaker for dependencies that can fail for long, and define what the user sees meanwhile.
- Translate external models at the client (anti-corruption layer); they never reach the domain.
