# Code Review

Review is a collaborative quality gate: the reviewer protects correctness, security, maintainability, and consistency with the standards. It is not a style battlefield — style is enforced by tooling.

## Author responsibilities

- Self-review the diff before requesting review; remove debug code and unrelated changes.
- Keep PRs small and descriptions complete; link the task and acceptance criteria.
- Explain non-obvious decisions in the PR description or commit body.
- Respond to every comment; mark resolved only after addressing or agreeing.
- If AI assisted the change, verify every line yourself; you own the result.

## Reviewer responsibilities

- Review the diff against the task and the playbook standards, not personal preference.
- Verify tests actually cover the behavior and edge cases; run the code when needed.
- Check security, data integrity, compatibility, and observability.
- Classify findings by severity so the author knows what blocks the merge:

| Prefix | Meaning | Blocks merge? |
|---|---|---|
| `[blocking]` | Bug, security issue, broken rule, missing test, data loss risk | Yes |
| `[important]` | Maintainability/performance risk that should be fixed | Should fix |
| `[nit]` | Minor style/wording suggestion | No |
| `[question]` | Genuine question or request for clarification | Until answered |

- Approve when the change is correct and mergeable; do not block on optional preferences.
- Complete reviews within one business day (target: 4 working hours).

## Review checklist

1. **Task:** every acceptance criterion is satisfied; out-of-scope items are untouched.
2. **Design:** fits the architecture and domain boundaries; no unnecessary complexity.
3. **Correctness:** edge cases, failures, concurrency, nullability, error handling.
4. **Security:** input validation, authorization, secrets, sensitive logging.
5. **Performance:** N+1 queries, unbounded data, blocking async, bundle regressions.
6. **Style:** enforced by tooling and green checks; spot-check mandatory formatting rules.
7. **Tests:** meaningful assertions, negative cases, no sleeps, no disabled tests.
8. **Compatibility:** API/event/schema contracts versioned; migrations reversible.
9. **Observability:** new flows log their outcome as defined in `governance/quality/logging-standard.md`; metrics and traces for critical paths.
10. **Docs:** README/ADR/OpenAPI updated with the change.

## Comment etiquette

- Comment on the code, not the person; explain the reason and suggest an alternative.
- Link to the standard or documentation when citing a rule.
- Avoid rewriting the author's code in comments unless asked; small code suggestions are welcome.
- If a discussion goes beyond two rounds, move to a call and record the decision in the PR.

## Handling disagreements

When reviewer and author disagree on a significant design choice: escalate to the tech lead or record an ADR. Standards conflicts are resolved by updating the playbook, not by silently ignoring rules.
