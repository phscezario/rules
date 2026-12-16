# Architecture Decision Records (ADR)

An ADR records an important decision, the context that forced it, and its consequences. It is short, immutable once accepted, and lives in the repository (`docs/adr/`).

## When to create an ADR

Create one when a decision:

- changes a public API, event contract, or data schema in a breaking way;
- introduces or removes a framework, database, broker, cloud service, or architectural pattern;
- changes ownership of data or a module boundary (including extracting a service);
- has significant security, compliance, cost, or operational impact;
- is expensive to reverse.

Small reversible choices stay in code review/PR discussion — do not create an ADR for every library bump.

## Process

1. **Propose:** copy `tooling/templates/adr-template.md` to `docs/adr/NNNN-short-kebab-title.md` (next free number).
2. **Fill:** context, decision, alternatives considered, consequences, follow-ups.
3. **Discuss:** open a PR referencing the related task key; reviewers challenge alternatives and consequences.
4. **Accept:** merge the PR with status `Accepted`; implement in the same or linked PR.
5. **Supersede:** never edit accepted decisions beyond typo fixes. Create a new ADR and mark the old one `Superseded by ADR-NNNN`.

## Rules

- One decision per ADR.
- Include at least one realistic alternative and why it was rejected.
- State negative consequences explicitly (trade-offs, migration cost, operational burden).
- Link ADRs from the README/architecture docs and from related tasks.
- Naming: `NNNN-kebab-case-title.md`, sequential numbers, zero-padded to 4 digits (`0001-database-per-bounded-context.md`).

## Status lifecycle

```text
Proposed -> Accepted -> Deprecated
                    \-> Superseded by ADR-NNNN
```

## Minimal template

```markdown
# ADR-NNN: Title

- Status: Proposed | Accepted | Deprecated | Superseded by ADR-NNN
- Date: YYYY-MM-DD
- Deciders: names
- Related tasks: KEY-123

## Context
## Decision
## Alternatives considered
## Consequences
## References
```
