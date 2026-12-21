# AI Domain Rules — Backend

Applies to .NET/C# and Node backends.

## Must

- Follow `backend/dotnet/` or `backend/node/` standards.
- Validate all external input at the boundary; do not trust clients.
- Enforce authorization on every endpoint/handler (authentication is not authorization).
- Use the hexagonal structure: `Api` (`Endpoints/`, `Models/`), `Application` (`Abstractions/`, `Services/`, `Models/`), `Domain` (`Entities/`, `ValueObjects/`, `Enums/`, `Rules/`), `Infrastructure` (`Persistence/`, `Clients/`, `Background/`), `Workers` (`Consumers/`, `Clients/`, `Endpoints/`, `Models/`). Dependencies point inward; domain logic stays out of endpoints and infrastructure.
- Async all the way: no `.Result`, `.Wait()`, or sync-over-async.
- Log the outcome of every use case, external call, consumer, and routine as a structured event (`governance/quality/logging-standard.md`); never log secrets or personal data.
- Use parameterized queries / ORM parameter binding; never concatenate SQL.
- Return consistent error contracts (problem details) without leaking stack traces.
- Include migrations and rollback considerations for schema changes.
- Keep migrations automatic in development and hosted staging, and explicit in production.
- Add unit tests for domain rules and integration tests for persistence/APIs.
- Keep `dev` and `staging` runnable locally (launch profiles in .NET, scripts in Node); see `governance/workflows/local-development.md`.

## C# essentials

- 4 spaces, Allman braces, braces mandatory; expression body (`=>`) with expression on the next line.
- Nullable reference types enabled; warnings as errors.
- XML documentation (`///`) mandatory on every public type and member; endpoints (`Endpoints/`, named methods, no inline lambdas) and abstractions (`Abstractions/`) are always public, so they are always documented.
- DTOs at the API boundary; do not expose EF entities.
- `CancellationToken` on async operations that support cancellation.

## Must not

- Hardcode secrets, connection strings, or API keys.
- Catch and swallow exceptions; catch only what you can handle.
- Add repositories/UoW abstractions that only forward to EF without a real need.
- Modify production data without an explicit migration/runbook.

## Quality commands (typical)

```bash
dotnet format --verify-no-changes
dotnet build
dotnet test
```
