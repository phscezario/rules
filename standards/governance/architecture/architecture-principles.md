# Architecture Principles

Architecture is **hybrid**: mandatory rules protect quality, security, and consistency; architectural choices are context-dependent and must be justified. Never introduce a pattern, layer, or service without a concrete problem it solves.

## Default architecture per system size

| System | Default approach |
|---|---|
| Small CRUD / internal tool | Modular monolith with feature folders; simple layered structure (endpoint/controller -> service -> data) |
| Product with real business rules | Modular monolith with bounded contexts; Domain + Application + Infrastructure + Presentation in the core contexts only |
| Large/multi-team platform | Independently deployable services per bounded context, integrated via explicit APIs/events; contracts and ownership documented |

Evolution path: start modular monolith -> extract modules with clear boundaries -> extract services only for independent scaling/ownership/deployment needs.

## Mandatory rules (MUST)

- **Explicit boundaries:** modules/contexts expose a small public surface and hide implementation details.
- **Dependency direction:** business/domain code must not depend on frameworks, databases, UI, or transport details.
- **Contracts validated at boundaries:** external input (HTTP, queues, files, CLI) is validated and mapped to internal types; internal models never leak raw infrastructure types.
- **Single source of truth:** each data record has one owning module/context; others access it via APIs/events, not direct DB access.
- **Configuration via environment:** no environment-specific values or secrets in code; support 12-factor style configuration.
- **Observability built in:** structured logs, health endpoints, correlation/trace IDs, and key metrics for critical flows.
- **Failure handling:** timeouts, retries with backoff where safe, idempotency for retried operations, graceful degradation for non-critical dependencies.
- **Backward compatibility:** version public APIs/events/schemas when breaking changes are unavoidable; use expand/contract for data migrations.

## Recommended rules (SHOULD)

- Organize by feature/bounded context first, then by technical concern inside the module.
- Keep the number of deployable units as small as the ownership/scaling needs allow.
- Prefer synchronous HTTP/OpenAPI contracts for request/response, asynchronous events for decoupling and integration.
- Use a modular monolith before microservices unless there is a demonstrated need.
- Make time, randomness, and external I/O injectable for testability.

## Patterns — when to use

| Pattern | Use when | Do not use when |
|---|---|---|
| Layered (Presentation/Application/Domain/Infrastructure) | Business rules exist and must be isolated | Pure CRUD prototypes |
| Hexagonal / Ports & Adapters | Multiple I/O boundaries or you want to isolate core from infrastructure | Small apps without real boundaries |
| CQRS | Read/write models differ significantly in shape or load | CRUD where one model serves both |
| Event-driven | Cross-context integration, async workflows, audit/reactions | Simple request/response flows |
| Microservices | Independent deployment/scaling/ownership required | One team, unclear boundaries, no operational maturity |
| BFF | Different clients need tailored APIs | Single client with simple needs |

## Anti-patterns to reject

- Distributed monolith (services coupled by shared databases or synchronous chains).
- Shared database across bounded contexts.
- Generic "Common/Shared/Utils" projects with no ownership and hidden coupling.
- Interface + single implementation + factory for every class (ceremony without value).
- Anemic domain with business rules spread across controllers and SQL.
- CQRS/event sourcing/microservices introduced "just in case".

## Decisions

Record architecturally significant decisions as ADRs (see `governance/architecture/adr-process.md` and `tooling/templates/adr-template.md`). Significant means: public contract change, new component/store/framework, ownership change, security/compliance impact, or hard-to-reverse trade-off.
