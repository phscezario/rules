# SOLID, Pragmatically

SOLID is a guide to reduce coupling and increase cohesion — not a checklist to maximize the number of classes.

## Single Responsibility (SRP)

- A module/class has one reason to change: one actor or business capability.
- Apply at the module and bounded-context level too; large files are a symptom.
- Do not split a cohesive class artificially into "getters" and "setters" services.

## Open/Closed (OCP)

- Extend behavior through composition and strategy/plugins when new variations are likely.
- Do not introduce an interface for every class "just in case"; add the seam when the second implementation or a real testing need appears.

## Liskov Substitution (LSP)

- Subtypes must honor the contract: no strengthened preconditions, no weakened postconditions, no throwing for supported operations.
- Prefer composition over fragile inheritance hierarchies.

## Interface Segregation (ISP)

- Keep interfaces small and client-focused; avoid "fat" interfaces that force unused dependencies.
- Consumers should depend only on what they use; define ports near the consumer when it clarifies boundaries.

## Dependency Inversion (DIP)

- Domain/business policies must not depend on infrastructure details; both depend on abstractions where boundaries exist (database, messaging, external APIs).
- Inject dependencies through constructors (C#), parameters, or module boundaries; avoid service locators and global singletons.
- Not every dependency needs an abstraction: standard libraries, value objects, and stable in-process types are fine to depend on directly.

## Warning signs

| Smell | Likely violation | Fix |
|---|---|---|
| Class with `And`/`Manager`/`Helper` in the name | SRP | Split by responsibility |
| `NotImplementedException` in a subtype | LSP | Reconsider hierarchy; use composition |
| Interface with 10+ unused methods for a consumer | ISP | Split interface |
| Domain importing EF/Dapper/HTTP types | DIP | Introduce a port at the boundary |
| Abstraction with a single implementation and no boundary | Over-engineering | Remove it |
