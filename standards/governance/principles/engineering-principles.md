# Engineering Principles

Universal principles for every project, language, and AI tool. Rules marked **MUST** are non-negotiable; **SHOULD** can be adapted with justification.

## 1. Solve the real problem

- **MUST** start from the problem, the user, and the outcome — not from a framework or pattern.
- **MUST NOT** add abstractions, layers, or microservices beyond the mandatory structures (`governance/architecture/architecture-principles.md`) without a concrete problem they solve.
- **SHOULD** prefer the simplest design that meets today's requirements and leaves room for the next likely change.

## 2. Make it correct, then clear, then fast

- **MUST** satisfy acceptance criteria and invariants before optimizing.
- **MUST** name things using the Ubiquitous Language of the domain.
- **SHOULD** prefer readable code over clever code; avoid comments, and when one is needed explain *why*, in English.

## 3. Small, reversible changes

- **MUST** keep changes focused on one task and reviewable in isolation.
- **MUST** keep `master` (and `develop` when used) always releasable.
- **SHOULD** ship thin vertical slices instead of long-lived branches.

## 4. Quality is automated

- **MUST** enforce style and correctness with linters, formatters, analyzers, and automated tests.
- **MUST NOT** bypass quality gates (`--no-verify`, silenced rules, skipped tests without an agreed reason).
- **MUST** treat warnings as errors in new projects.

## 5. Security and privacy by default

- **MUST** validate input at boundaries, authorize every request, and protect secrets.
- **MUST NOT** log sensitive data or commit credentials.
- **SHOULD** apply least privilege and secure defaults (see `governance/quality/security-checklist.md`).

## 6. Explicit contracts and errors

- **MUST** validate and version external contracts (APIs, events, schemas).
- **MUST** handle errors explicitly and return meaningful, consistent responses.
- **MUST NOT** swallow exceptions.

## 7. Testing is part of the deliverable

- **MUST** add or update automated tests for every behavior change and bug fix.
- **MUST** verify acceptance criteria, including failure and boundary cases.
- **SHOULD** follow the test pyramid in `governance/quality/testing-strategy.md`.

## 8. Documentation as code

- **MUST** deliver internal and external documentation with every feature (see `governance/principles/documentation.md`).
- **MUST** document non-obvious decisions with ADRs and keep README/runbooks current.
- **SHOULD** make documentation discoverable in the repository, close to the code.

## 9. Ownership and continuous improvement

- **MUST** leave the codebase better than found within the scope of the task.
- **SHOULD** record technical debt as linked tasks with measurable impact.
- **MUST** raise conflicts between standards and project needs explicitly instead of silently ignoring rules.
