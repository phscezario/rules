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

## XML documentation (MUST)

Every public or protected type and member has an XML documentation comment (`///`). The build enforces it: `GenerateDocumentationFile` with `CS1591`, `CS1572`, `CS1573`, and `CS1574` as errors, configured by `Directory.Build.props` and `Phscezario.Engineering`.

```csharp
/// <summary>
/// Captures an authorized payment, charging the customer.
/// </summary>
/// <param name="paymentId">Identifier of the authorized payment.</param>
/// <param name="cancellationToken">Cancels the call to the payment provider.</param>
/// <returns>The captured payment.</returns>
/// <exception cref="PaymentAlreadyCapturedException">The payment was captured earlier.</exception>
public async Task<CapturedPayment> CaptureAsync(Guid paymentId, CancellationToken cancellationToken)
```

| Tag | When |
|---|---|
| `<summary>` | Always: what it is or does, in business terms |
| `<param>`, `<typeparam>` | Every parameter and type parameter |
| `<returns>` | Every non-void method, including what an empty or `null` result means |
| `<exception>` | Exceptions the caller is expected to handle |
| `<inheritdoc />` | Interface implementations and overrides that do not change the contract |
| `<remarks>`, `<example>` | Rules, units, side effects, or usage that are not obvious |

- English, full sentences ending with a period, written for someone who has not read the implementation.
- Explain meaning, rules, units, and limits; never restate the name. `Gets or sets the amount.` is not documentation; `Amount in the payment currency, with two decimal places.` is.
- Reference types with `<see cref="..." />` so renames are checked by the compiler.
- Update the documentation in the same change as the behavior.
- Endpoint documentation also feeds the OpenAPI document (`Microsoft.AspNetCore.OpenApi`).

### Endpoints and abstractions (MUST)

These two are the contracts other people read: endpoints for API consumers, abstractions for whoever implements or calls a port. The compiler checks only public members, so both must be public:

- Endpoints live in a `public static` class in `Endpoints/`, with one named method per route. Map routes with method groups (`app.MapPost("/v1/payments/{id}/capture", PaymentEndpoints.CaptureAsync);`), never inline lambdas: a lambda cannot carry documentation, and its route reaches OpenAPI without any description.
- Request and response models in `Api/Models/` are public and document every property; the text becomes the OpenAPI schema description.
- Interfaces in `Abstractions/` are public and document the contract every implementation must honor: what it guarantees, what `null` or an empty result means, and which exceptions it throws.

The architecture test fails when an endpoint or abstraction is not public. Anchor each assembly on a type that is always public, such as an endpoint class or a service:

```csharp
using System.Reflection;
using System.Runtime.CompilerServices;
using Xunit;

namespace Payments.Architecture.Tests;

public sealed class ArchitectureTests
{
    private static readonly Assembly[] ProductAssemblies =
    [
        typeof(PaymentEndpoints).Assembly,
        typeof(CapturePaymentService).Assembly,
    ];

    [Fact]
    public void Endpoints_and_abstractions_are_public()
    {
        var hiddenTypes = ProductAssemblies
            .SelectMany(assembly => assembly.GetTypes())
            .Where(type => IsEndpointOrAbstraction(type) && !type.IsPublic && !type.IsNested)
            .Where(type => !type.IsDefined(typeof(CompilerGeneratedAttribute)))
            .Select(type => type.FullName)
            .ToList();

        Assert.Empty(hiddenTypes);
    }

    private static bool IsEndpointOrAbstraction(Type type)
    {
        var typeNamespace = type.Namespace ?? string.Empty;

        return typeNamespace.Contains(".Endpoints", StringComparison.Ordinal)
            || typeNamespace.Contains(".Abstractions", StringComparison.Ordinal);
    }
}
```

The compiler does not report a member that has `<param>` or `<returns>` but no `<summary>`; review catches it.

- Exempt: projects whose name ends with `Tests`, EF Core migrations (`[**/Migrations/*.cs]` in `.editorconfig`), and generated code. `internal` and `private` members follow the comment rule in `governance/principles/clean-code.md`.

## C# conventions (MUST)

- **Async all the way:** `async`/`await`; no `.Result`, `.Wait()`, `.GetAwaiter().GetResult()`. Accept and pass `CancellationToken` on cancellable operations. Use `ConfigureAwait(false)` in libraries.
- **Errors:** catch only exceptions you can handle; never swallow; use specific exception types; return consistent API errors (Problem Details) without stack traces.
- **Null handling:** nullable reference types enabled; validate arguments (`ArgumentNullException.ThrowIfNull`); do not use `!` to silence warnings without a proven invariant.
- **Time & randomness:** use `TimeProvider` instead of `DateTime.Now`/`UtcNow` directly in testable code.
- **LINQ:** materialize once when enumerating multiple times; avoid multiple enumeration of `IEnumerable<T>`; no blocking queries in async paths.
- **Records/DTOs:** immutable records for messages/DTOs; `init`/`required` where applicable; validate at boundaries (FluentValidation or DataAnnotations) and map to domain types.
- `var` only when the type is apparent from the right side; otherwise explicit type.
- Prefer primary constructors for services with simple injection where it improves clarity; keep constructors free of logic.

## Hexagonal structure (MUST)

One project per layer, dependencies pointing inward. Concepts: `governance/architecture/domain-driven-design.md`.

```text
src/
  <Product>.Domain/
    Entities/               # entities and aggregate roots
    ValueObjects/
    Enums/
    Rules/                  # calculations, policies, automatic rules
  <Product>.Application/
    Abstractions/           # interfaces implemented by Infrastructure
    Services/               # use cases
    Models/                 # inputs and outputs of the use cases
  <Product>.Infrastructure/
    Persistence/            # DbContext, Configurations/
      Repositories/
      Migrations/
    Clients/                # external systems: identity provider, Slack, email
    Background/             # scheduled and recurring routines
  <Product>.Api/
    Endpoints/              # thin HTTP adapters
    Models/                 # what enters and leaves through the route
  <Product>.Workers/        # only when the product consumes messages
    Consumers/
    Clients/                # clients used only by the worker
    Endpoints/              # health and operational routes
    Models/                 # message contracts
tests/
  <Product>.Domain.Tests/
  <Product>.Application.Tests/
  <Product>.Api.IntegrationTests/
```

| Project | May reference | Never contains |
|---|---|---|
| Domain | Nothing | EF Core, HTTP, DTOs, configuration |
| Application | Domain | `DbContext`, `HttpClient`, `HttpContext` |
| Infrastructure | Application, Domain | Business rules |
| Api, Workers | Application; Infrastructure only to register dependencies | Business rules, `DbContext` in endpoints or consumers |

- `Abstractions/` holds only ports implemented by Infrastructure. Do not create an interface for a service with a single implementation.
- `Models/` holds data without behavior. `Api/Models` is the HTTP contract and `Application/Models` is the use case contract; map between them, and never put an entity in either.
- `Background/` and `Consumers/` only trigger a use case in `Services/`; they hold no business rules.
- A client used by both Api and Workers belongs to `Infrastructure/Clients/`, not duplicated in each.
- `Rules/` is for rules that span entities or calculate results; a rule about one entity stays inside that entity.
- Business rules live in Domain; `Services/` load, call the domain, and save.
- Every file lives in the folder for its role and feature; nothing sits loose at the project root except `Program.cs` and configuration. This applies even when the folder has a single file.
- Create a folder only when it has a file. Namespaces follow folders.
- When a folder grows, group it by feature: `Endpoints/Payments/`, `Services/Payments/`.
- Add other folders only for a role not covered above, such as `Events/` in Domain, `Validators/` in Application, or `Middleware/` in Api.
- Existing projects keep equivalent names already in use (`Contracts`, `Interfaces`, `Handlers`); do not mix both in one project.
- An architecture test **MUST** check that Domain references no other layer, that Application does not reference Infrastructure, EF Core, or ASP.NET Core, and that endpoints and abstractions are public (see XML documentation).
- Do not expose EF entities from API endpoints; map to DTOs/response models.
- Repositories only where they add value over direct `DbContext` usage (aggregate boundaries, complex query encapsulation); avoid generic `IRepository<T>` wrappers.

## EF Core (MUST)

- Migrations committed; never `EnsureCreated` in production; review generated migrations before applying.
- Apply migrations automatically in development and hosted staging; never at startup in production, and never from a local run against staging. Snippet: `governance/workflows/local-development.md`.
- Queries are async with `CancellationToken`; project with `Select` for read paths; `AsNoTracking` for read-only queries; include only needed navigations to avoid N+1.
- Use expand/contract migrations for zero-downtime/rollback safety.
- Concurrency, outbox, and consumers: `governance/architecture/data-and-messaging.md`.
- `DbContext` scoped per request; never shared across threads or used in background tasks without a created scope.

## ASP.NET Core APIs (MUST)

- Endpoints thin: validate -> call use case -> map result. No business logic in controllers or minimal API handlers.
- Authorization explicitly on every endpoint (`RequireAuthorization`, policies, resource checks); authentication is not authorization.
- Follow `governance/architecture/api-design.md`.
- Validation errors return `400` Problem Details; conflicts `409`; not found `404`; do not leak existence of resources the caller cannot access.
- OpenAPI generated and current (Swagger/Swashbuckle or built-in OpenAPI).
- Health checks (`/health`, `/health/ready`), and logs as defined in `governance/quality/logging-standard.md`: OpenTelemetry, `[LoggerMessage]` events, no interpolated messages.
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
