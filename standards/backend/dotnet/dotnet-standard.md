# .NET / C# Standard

Enforced by `Phscezario.Engineering` (NuGet: globalconfig + `buildTransitive` props + Roslyn analyzer `PHSE0001` + code fix) and the generated `.editorconfig`.

## Formatting (MUST)

- **Indentation:** 4 spaces for C# (2 spaces for `.csproj`, `.props`, `.targets`, JSON, YAML, Markdown). LF line endings, final newline.
- **Braces:** mandatory for every `if`, `else`, `for`, `foreach`, `while`, `do`, `using`, and `switch` section (`csharp_prefer_braces = true:error`, `IDE0011` error). Never single-line `if (...) return;`.
- **Allman style:** opening brace on its own line; `else`, `catch`, `finally` also on their own line after `}`.
- **Expression-bodied members/lambdas (`=>`):** allowed only for single expressions, and the expression MUST start on the line after `=>` (analyzer `PHSE0001`). Otherwise use a block body.

```csharp
public sealed class Calculator
{
    public int Double(int value) =>
        value * 2;

    public int SafeDouble(int value)
    {
        if (value == 0)
        {
            return 0;
        }

        return value * 2;
    }

    public int[] DoubleAll(int[] values)
    {
        return values.Select(value =>
            value * 2).ToArray();
    }
}
```

Not allowed:

```csharp
public int Double(int value) => value * 2; // PHSE0001
if (value > 0) return value; // IDE0011 + IDE0055
var doubled = values.Select(value => value * 2); // PHSE0001
```

- **Strings:** double quotes (`"text"`); verbatim `@"..."` or raw string literals `"""..."""` for multiline; interpolation `$"..."`; never single-quoted strings (char literals only).
- **Namespaces:** file-scoped (`namespace Payments.Api;`), one type per file, filename matches type name.
- Private fields `_camelCase`; locals/parameters `camelCase`; types/members `PascalCase`; constants `PascalCase`; interfaces `IPascalCase`; async methods end with `Async`.
- Accessibility modifiers explicit on non-interface members.

## Project baseline (MUST)

`Directory.Build.props` (from `tooling/dotnet/templates`):

- `<Nullable>enable</Nullable>`, `<ImplicitUsings>enable</ImplicitUsings>`, `<LangVersion>latest</LangVersion>`.
- `<TreatWarningsAsErrors>true</TreatWarningsAsErrors>`, `<EnforceCodeStyleInBuild>true</EnforceCodeStyleInBuild>`, `<AnalysisLevel>latest-recommended</AnalysisLevel>`.
- `<Deterministic>true</Deterministic>`; `ContinuousIntegrationBuild` when `CI=true`.
- Central Package Management via `Directory.Packages.props`; no versions inline in `.csproj` once CPM is enabled.

Install the standards package per project:

```bash
dotnet add package Phscezario.Engineering
```

## C# conventions (MUST)

- **Async all the way:** `async`/`await`; no `.Result`, `.Wait()`, `.GetAwaiter().GetResult()`. Accept and pass `CancellationToken` on cancellable operations. Use `ConfigureAwait(false)` in libraries.
- **Errors:** catch only exceptions you can handle; never swallow; use specific exception types; return consistent API errors (Problem Details) without stack traces.
- **Null handling:** nullable reference types enabled; validate arguments (`ArgumentNullException.ThrowIfNull`); do not use `!` to silence warnings without a proven invariant.
- **Time & randomness:** use `TimeProvider` instead of `DateTime.Now`/`UtcNow` directly in testable code.
- **LINQ:** materialize once when enumerating multiple times; avoid multiple enumeration of `IEnumerable<T>`; no blocking queries in async paths.
- **Records/DTOs:** immutable records for messages/DTOs; `init`/`required` where applicable; validate at boundaries (FluentValidation or DataAnnotations) and map to domain types.
- `var` only when the type is apparent from the right side; otherwise explicit type.
- Prefer primary constructors for services with simple injection where it improves clarity; keep constructors free of logic.

## Layered structure (default for business apps)

```text
src/
  <Product>.Domain/          # entities, value objects, domain events, invariants (no infrastructure deps)
  <Product>.Application/     # use cases, interfaces/ports, DTOs, validation
  <Product>.Infrastructure/  # EF Core, external clients, messaging, file system
  <Product>.Api/             # endpoints/controllers, middleware, DI composition
tests/
  <Product>.Domain.Tests/
  <Product>.Application.Tests/
  <Product>.Api.IntegrationTests/
```

- Domain references nothing; Application references Domain; Infrastructure references Application/Domain; Api references Application/Infrastructure.
- Do not expose EF entities from API endpoints; map to DTOs/response models.
- Repositories only where they add value over direct `DbContext` usage (aggregate boundaries, complex query encapsulation); avoid generic `IRepository<T>` wrappers.

## EF Core (MUST)

- Migrations committed; never `EnsureCreated` in production; review generated migrations before applying.
- Apply migrations automatically in development and hosted staging; never at startup in production, and never from a local run against staging. Snippet: `governance/workflows/local-development.md`.
- Queries are async with `CancellationToken`; project with `Select` for read paths; `AsNoTracking` for read-only queries; include only needed navigations to avoid N+1.
- Use expand/contract migrations for zero-downtime/rollback safety.
- `DbContext` scoped per request; never shared across threads or used in background tasks without a created scope.

## ASP.NET Core APIs (MUST)

- Endpoints thin: validate -> call use case -> map result. No business logic in controllers or minimal API handlers.
- Authorization explicitly on every endpoint (`RequireAuthorization`, policies, resource checks); authentication is not authorization.
- Validation errors return `400` Problem Details; conflicts `409`; not found `404`; do not leak existence of resources the caller cannot access.
- OpenAPI generated and current (Swagger/Swashbuckle or built-in OpenAPI).
- Health checks (`/health`, `/health/ready`), structured logging with scopes/correlation IDs, no secrets in logs.
- Configuration via `IOptions<T>` bound from `appsettings.json` + environment; secrets from secret manager/Key Vault/environment — never committed.

## Environments (MUST)

- Every runnable project has `appsettings.Development.json` (DEV), `appsettings.Staging.json` (STG), and the `dev` and `staging` launch profiles.
- Switch with `dotnet run --launch-profile dev` or `dotnet run --launch-profile staging`; never by editing a file.
- Staging secrets use their own User Secrets store. Run projects natively; Docker is only for infrastructure. Details and snippets: `governance/workflows/local-development.md`.

## Tests (MUST)

- xUnit; test names describe behavior and outcome (`Handle_returns_conflict_when_order_already_paid`).
- Domain/Application unit tests with pure objects; integration tests via `WebApplicationFactory<Program>` and real dependencies with Testcontainers.
- Use `TimeProvider` fake in tests; no `Thread.Sleep`; no shared mutable state between tests.

## Quality gate

```bash
dotnet format --verify-no-changes
dotnet build -warnaserror
dotnet test
```
