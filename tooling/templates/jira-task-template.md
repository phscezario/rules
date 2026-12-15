# Jira Task — Description Template (DDD)

**Summary:** `[<ProjectName>] - <Imperative, specific title>`

**Issue Type:** Story | Task | Bug | Spike
**Epic / Parent:** `<EPIC-KEY>`
**Components:** `<bounded context / module>`
**Labels:** `domain:<context>` (optional)
**Story Points (Fibonacci):** `1 | 2 | 3 | 5 | 8` — 8 is the hard ceiling, only with recorded justification and approval; 13+ must be split

---

### Context / Bounded Context

Where the change lives (bounded context, module, capability) and the current behavior.

### Problem

The pain, gap, or need and why it matters now. Include evidence when available (metrics, incident, ticket).

### Objective

Expected outcome in 1–3 sentences. Outcome, not solution steps.

### Ubiquitous Language

| Term | Meaning |
|---|---|
| `<Term>` | `<Definition used by the business and in code>` |

### Aggregates, Entities & Value Objects

- **Aggregate:** `<name>` — `<consistency boundary / responsibility>`
- **Entities:** `<names>`
- **Value Objects:** `<names>` (e.g., `Money`, `Email`, `OrderId`)
- **Domain Events:** `<name, payload summary>` (or `N/A`)

### Business Rules

- **BR1:** `<rule or invariant that must always hold>`
- **BR2:** `<rule>`

### Acceptance Criteria

- [ ] **AC1** — Given `<context>`, when `<action>`, then `<observable outcome>`.
- [ ] **AC2** — Given `<invalid/failure scenario>`, when `<action>`, then `<expected error behavior>`.
- [ ] **AC3** — `<edge case or boundary condition>`.

### Technical Considerations

- **Contracts / APIs:** `<endpoints, DTOs, versioning>`
- **Events / Messaging:** `<produced/consumed events, idempotency>`
- **Data & migrations:** `<schema changes, backfill, rollback>`
- **Security:** `<authn/authz, input validation, sensitive data>`
- **Observability:** `<logs, metrics, traces, alerts>`
- **Performance:** `<expected volume, limits>`
- **Compatibility:** `<breaking changes, consumers impacted>`

### Out of Scope

- `<what must not be done in this task>`

### Dependencies & Risks

- **Dependencies:** `<tasks, teams, external systems>`
- **Risks:** `<risk>` → `<mitigation>`

### Definition of Done

- [ ] Implementation complete and merged into the target branch
- [ ] All Acceptance Criteria verified
- [ ] Automated tests added/updated and passing
- [ ] Linters, formatters, and quality gate green
- [ ] Code review approved
- [ ] Documentation and ADR updated when applicable
- [ ] No secrets or new vulnerabilities introduced
- [ ] Jira updated (status, links, comments)
