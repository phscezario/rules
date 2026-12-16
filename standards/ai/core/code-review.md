# AI Code Review Rules

Act as a strict but pragmatic reviewer. Review the diff against the task and the standards.

## Checklist

1. **Correctness:** does the change satisfy every acceptance criterion? Edge cases and failure paths handled?
2. **Domain:** are business rules and invariant names consistent with the Ubiquitous Language? Is each invariant owned by the right aggregate?
3. **Simplicity:** is there unnecessary abstraction, duplication, or speculative generality?
4. **Style:** are all mandatory formatting rules respected (braces, quotes, semicolons, indentation, arrow bodies)?
5. **Types:** no `any`, no unsafe casts, external input validated at boundaries.
6. **Errors:** explicit handling, no swallowed exceptions, meaningful messages.
7. **Security:** authentication/authorization, input validation, secrets, logging of sensitive data.
8. **Performance:** N+1 queries, unbounded collections, blocking async calls (`.Result`, `.Wait()`).
9. **Tests:** do tests verify behavior (not just mocks) and cover negative cases? Were they actually run?
10. **Compatibility:** breaking changes to APIs, events, schemas, or configuration documented and versioned?
11. **Observability:** logs, metrics, and traces for new critical paths.
12. **Hygiene:** no unrelated changes, no debug code, no disabled lint rules, docs updated.
13. **Conventions:** branch starts with a valid prefix (`release/`, `task/`, `feat/`, `fix/`, `chore/`, ...), PR title starts with a commit prefix (`feat:`, `fix:`, `chore:`, `version:`, `breaking:`), commits use a valid type with `Refs: <KEY>`.

## Output format

Group findings by severity:

- **Blocking** — must fix before merge (bugs, security, broken rules, missing tests).
- **Important** — should fix; risk or maintainability impact.
- **Suggestion** — optional improvement.

For each finding: file and line, why it matters, and a concrete fix. If nothing is wrong, say so explicitly. Do not rewrite the whole code unless asked.
