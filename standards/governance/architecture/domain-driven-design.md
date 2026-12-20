# Domain-Driven Design (Pragmatic)

Every backend uses DDD inside a hexagonal structure. Strategic design (language, boundaries) and the layers below always apply; tactical patterns (aggregates, domain events, factories) apply where there are rules to protect.

## Strategic design

- **Ubiquitous Language:** one shared vocabulary between business and code. The same term appears in the task (Jira description), documentation, class/type names, API fields, and events. Record terms in the task's *Ubiquitous Language* table and keep a glossary in `docs/architecture/`.
- **Bounded Context:** an explicit boundary where a term has a single meaning. The same word may mean different things in different contexts (e.g., `Order` in Sales vs. Fulfillment). Do not force one model across contexts.
- **Context Mapping:** document how contexts integrate: shared kernel, customer/supplier, conformist, anti-corruption layer (ACL), published language. Prefer integration via explicit contracts (DTOs, events, APIs) rather than sharing domain models.
- **Subdomains:** classify as core (competitive advantage, invest most), supporting, or generic (buy/use libraries). Complexity and rigor should follow business value.

## Tactical patterns — when to use them

| Pattern | Use when | Avoid when |
|---|---|---|
| Entity | Identity and lifecycle matter | Data is only read/displayed |
| Value Object | Equality is defined by values; immutable (Money, Email, Period) | Primitive is clearly sufficient and has no rules |
| Aggregate | A cluster of objects that must stay consistent under invariants | Objects change independently |
| Domain Event | Other parts must react to something that happened | Simple in-process notification is enough |
| Domain Service | Business rule does not belong to a single entity/VO | Anemic operation on one entity |
| Repository | You need to load/save aggregates and isolate persistence | CRUD over a simple table with EF/Dapper directly |
| Factory | Construction is complex or hides invariants | Simple constructors suffice |

## Aggregate rules

- Protect invariants inside the aggregate root; outside code mutates only through the root's methods.
- Keep aggregates small: reference other aggregates by ID, not by object graph.
- One transaction = one aggregate where possible; use eventual consistency and domain events across aggregates.
- Domain objects do not depend on infrastructure (no EF attributes/HTTP types in pure domain; persistence mapping belongs to infrastructure).

## Layers and boundaries (MUST)

Hexagonal, ports and adapters, and onion architecture describe the same rule here: the domain is the center and dependencies point inward.

- **Port:** an interface the application needs, defined in `Abstractions/`.
- **Adapter:** code that connects the outside world. Endpoints and consumers drive the application; repositories and clients are driven by it.
- Folder names per stack: `backend/dotnet/dotnet-standard.md` and `backend/node/node-standard.md`.

```text
Presentation (API/UI)  ->  Application (use cases)  ->  Domain (entities, VOs, rules)
                                                        ^
Infrastructure (EF, HTTP clients, queues, files) -------+
```

- Dependencies point inward: Domain has no dependency on Application, Infrastructure, or Presentation.
- Application orchestrates use cases (load aggregate, invoke behavior, persist, publish events); it holds no business rules.
- Infrastructure implements ports defined by the inner layers (adapters).
- Do not create a repository or interface per table; create abstractions at real boundaries (persistence, external systems, time, messaging).

## Common mistakes

| Mistake | Fix |
|---|---|
| Controller, service, repository stack called hexagonal while the domain depends on EF Core | Remove infrastructure references from Domain; implement ports in Infrastructure |
| Confusing data flow with dependency direction | Data flows both ways; source code references point only inward |
| Interface for every class | Interfaces only for ports |
| Business rule in an endpoint, consumer, or SQL | Move it to an entity, value object, or `Rules/` |
| One aggregate loading half of the database | Split it and reference other aggregates by ID |
| Publishing events directly after saving | Outbox (`governance/architecture/data-and-messaging.md`) |

## Anemic vs. rich model

- **Anemic model** is acceptable for simple CRUD with little or no behavior.
- Move behavior into the domain model when invariants, state transitions, or calculations matter; avoid "services" that just get/set properties.

## Checklist for a task

1. Which bounded context owns this change?
2. Which terms must be added/updated in the Ubiquitous Language?
3. Which aggregate enforces each business rule/invariant?
4. Are new contracts (API/DTO/events) explicit and backward compatible or versioned?
5. Is each file in the right layer, with dependencies pointing inward?
6. Is the tactical pattern justified by real complexity?
