# Clean Code

Practical standards for readable, maintainable code in any language.

## Naming

- Use intention-revealing names in the domain's Ubiquitous Language: `capturePayment`, not `doIt`.
- Booleans read as predicates: `isActive`, `hasPermission`, `canRetry`.
- No abbreviations except widely understood ones (`id`, `url`, `http`).
- Name length proportional to scope; avoid disinformation and encodings (`IUserService`, `strName`).

## Functions and methods

- One responsibility per function; small enough to read without scrolling.
- Prefer 0–3 parameters; group related parameters into an object/record when they travel together.
- Use guard clauses to keep nesting shallow (max ~3 levels).
- Command-query separation: a function either changes state or returns data, not both without clear intent.
- Avoid boolean flag parameters that switch behavior; split into two functions.

## Control flow

- Braces are mandatory for every `if`/`else`/loop and for arrow functions (JavaScript/TypeScript).
- Follow the language formatting rules from the playbook (Stroustrup + `else` on a new line for JS/TS; Allman for C#; arrow bodies on the next line in C#).
- No dead code, commented-out code, or unused parameters/variables.
- Early returns over deeply nested `if`/`else` chains.

## Comments and documentation

- Avoid comments. Rename, extract, or add a test first; comment only when the code cannot express the reason.
- A necessary comment is short, in English, and explains **why** (constraint, trade-off, link to a decision), never what the code does.
- Never leave `TODO` without an owner and linked task.
- Documentation comments are not code comments. In .NET, XML documentation (`///`) is mandatory on every public type and member (`backend/dotnet/dotnet-standard.md`). In TypeScript, add TSDoc to exports of shared packages and libraries.
- Keep docs and code in the same change.

## Error handling

- Fail fast on invalid input; do not propagate invalid state.
- Catch only exceptions you can handle; never swallow errors.
- Error messages include context (what failed, which input/ID) without leaking secrets.

## Tests and examples

- Tests are first-class code: clear names describing behavior (`returns_409_when_idempotency_key_is_reused`).
- Arrange–Act–Assert, one behavior per test, no logic in tests.
- Prefer real objects over mocks; mock only at external boundaries.

## Size heuristics

| Element | Soft limit | Action when exceeded |
|---|---|---|
| Function | ~20–30 lines | Extract responsibilities |
| File | ~300–400 lines | Split by responsibility/domain concept |
| Nesting | 3 levels | Guard clauses / extract |
| Parameters | 3 | Introduce parameter object |

## Design habits

- Duplicate knowledge is the problem, not similar lines. Extract when the same rule appears a third time, or at once when copies must never diverge.
- Build what today's task needs; no options or extension points for a future guess.
- Talk to direct collaborators only: avoid chains such as `order.customer.address.city`.
- Replace primitives that carry rules with value objects (`Email`, `Money`).
- Replace magic values with named constants.
- Prefer composition to inheritance, and immutable data to shared mutable state.
- Make invalid states impossible to represent instead of checking for them everywhere.

## Changing existing code

- Refactoring keeps behavior. Keep it in separate commits from behavior changes.
- Before changing untested code, write a test that records the current behavior.
- Replace large legacy parts gradually behind a stable interface; no full rewrite without an ADR.
