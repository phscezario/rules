# Code Generation

## Quality bar for generated code

- Correct: satisfies the acceptance criteria and existing contracts.
- Consistent: matches the project's conventions and the playbook standards.
- Clear: names express domain intent; avoid comments; when one is needed, explain *why*, in English.
- Safe: input validation, authorization, no secrets, no injection paths.
- Tested: tests cover the new behavior and relevant edge/failure cases.
- Minimal: no speculative abstractions, no unused code, no dead configuration.

## Style essentials

### JavaScript / TypeScript

- Braces always (`if`, `else`, loops, arrow function bodies).
- `else` / `else if` / `catch` / `finally` on the line after `}`.
- Semicolons always; single quotes; backticks for apostrophes or interpolation; double quotes only in JSX/HTML attributes.
- 2-space indentation; `const` by default; strict equality.
- TypeScript: no `any` (use `unknown` + narrowing); validate external data at boundaries; use `type` imports.

### C# / .NET

- 4-space indentation; Allman braces; braces always for control flow.
- Expression-bodied members/lambdas: expression on the line after `=>`; otherwise use blocks.
- XML documentation (`///`) on every public type and member: `<summary>`, `<param>`, `<returns>`, and `<exception>` that explain meaning and rules; `<inheritdoc />` on implementations. Endpoints and abstractions are public and always documented; routes map to named methods, never inline lambdas.
- Async methods end with `Async` and accept `CancellationToken` when cancellable.
- DTOs at boundaries, domain types inside; do not leak EF entities from APIs.
- Nullable reference types enabled; warnings treated as errors.

### Infrastructure

- Pin versions; no `latest` tags in production.
- YAML: 2-space indentation; no tabs; quote ambiguous values.
- Containers: multi-stage builds, non-root user, pinned base image digests/tags.
- Never embed secrets; reference secret managers or OIDC.

## Tests generated with code

- Unit tests for domain rules and pure logic.
- Integration tests for persistence, messaging, and API contracts.
- Bug fixes: first add a failing test that reproduces the defect.
