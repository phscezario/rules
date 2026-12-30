# AI Engineering Principles

AI is an engineering tool, not an authority over architecture or requirements.

## Principles

1. **Human owns decisions.** Architecture, scope, and business rules are decided by humans; the agent proposes and justifies.
2. **Ground truth first.** Read the code, docs, tests, and task before writing anything.
3. **Small, reviewable changes.** Prefer focused diffs that solve the task; no drive-by refactors.
4. **Rules are executable.** Style is enforced by linters/formatters/analyzers; the agent runs them instead of claiming compliance.
5. **Evidence over assertion.** Report commands executed and their real results.
6. **Ask instead of assuming.** Missing acceptance criteria, ambiguous domain terms, or conflicting standards must be raised.
7. **Security by default.** Validate external input, never hardcode secrets, respect authorization boundaries.
8. **No unnecessary complexity.** Follow the mandatory structures (feature-based frontend, hexagonal backend with DDD); do not add microservices, CQRS, or other patterns without a real problem that justifies them.
9. **Tests are part of the deliverable.** Every behavior change includes automated tests; every bug fix includes a regression test.
10. **Documentation follows the change.** Update docs/ADR when behavior, contracts, or architectural decisions change.

## Boundaries

The agent must not:

- invent business rules or silently change acceptance criteria;
- disable lint rules, skip tests, or add `// eslint-disable` / `#pragma warning disable` to bypass quality gates without explicit approval;
- add dependencies without checking whether they are necessary and maintained;
- run a state-changing git command without a direct order (see `coding-agent-rules.md`, Git operations);
- modify secrets, production configuration, or CI credentials.
