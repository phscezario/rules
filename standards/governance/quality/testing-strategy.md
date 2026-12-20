# Testing Strategy

Tests are part of every deliverable. Every behavior change includes tests; every bug fix starts with a failing test that reproduces the defect. A feature without tests and documentation is not done; neither is left for a later task.

## Test pyramid (default)

| Level | Scope | Speed | Proportion (guide) |
|---|---|---|---|
| Unit | One function/class/use case; pure logic and domain rules | milliseconds | Most tests |
| Integration | Real database, HTTP, messaging, file system with real adapters (e.g., Testcontainers) | seconds | Core flows and boundaries |
| End-to-end | Full user flow through UI/API and dependencies | tens of seconds | Few critical journeys |

Do not use a "testing trophy" as an excuse to skip unit tests for domain rules or integration tests for persistence. Adapt proportions to the system, but keep the contract: fast feedback for logic, realistic tests for adapters and boundaries.

## What to test for every change

- **Happy path:** acceptance criteria (Given/When/Then).
- **Boundaries:** empty, minimum/maximum, off-by-one, long input, duplicates.
- **Failure paths:** invalid input, authorization denial, dependency failure, conflict/concurrency.
- **Regression:** each fixed bug gets a test that fails before and passes after the fix.

## Test design rules

- **One behavior per test.** Name tests by behavior and expected outcome: `returns_409_when_idempotency_key_is_reused`, `CalculateTotal_applies_discount_only_above_threshold`.
- **Arrange-Act-Assert** structure; no logic (loops/conditionals) in tests unless data-driven.
- **No sleeps.** Use fake clocks/injected time and async waits with timeouts; never `Thread.Sleep`/`setTimeout` for synchronization.
- **Deterministic:** no dependency on real network, current date, random seeds, or test execution order.
- **Meaningful assertions:** assert on behavior and values, not just "not null" or "no exception". Avoid asserting the mock was called unless the call is the behavior.
- **Mock only at boundaries:** external HTTP, email, payment providers, clock. Prefer real objects for domain logic and real databases (Testcontainers) for persistence.
- **Fixtures:** build test data with builders/factories; keep each test's relevant data visible in the test.
- **Test isolation:** each test creates its own state; no shared mutable static state.
- **No disabled tests** in merged code. Flaky tests are defects and must be fixed or deleted with a linked task.
- **Coverage is a signal, not a target:** new domain logic should be covered; do not write tautological tests to raise coverage.

## Tests beyond the pyramid

| Test | Use when |
|---|---|
| Architecture | Every layered backend: dependencies point inward |
| Contract | An API or event has consumers in another repository |
| Accessibility | Every web screen |
| Load | Before the first release and when expected volume changes |
| Property-based | Calculations and parsers with many input combinations |
| Mutation | Occasionally, to check that tests on critical rules detect mistakes |

## Per stack

### TypeScript / Frontend

- Runner: Vitest (default for Vite/React/Vue) or the framework's runner (Jest for Angular).
- Component tests: Testing Library, querying by role/label like a user; avoid testing implementation details.
- Mock network with MSW; do not mock your own hooks/services unless necessary.
- E2E: Playwright for critical journeys.

### .NET

- xUnit as default test framework; FluentAssertions optional; NSubstitute/Moq only at boundaries.
- `WebApplicationFactory<TEntryPoint>` for API integration tests; Testcontainers for real databases/brokers.
- Use `TimeProvider` and fake time; no `DateTime.Now` in production code under test.

### Node backend

- Vitest or Node's built-in test runner; Supertest/fetch for HTTP integration; Testcontainers for databases.

## Commands

Projects expose one quality command (for example `npm run quality` or `dotnet test`) documented in the README. CI runs the same commands as local development.
