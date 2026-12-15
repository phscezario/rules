# Jira Bug — Description Template (DDD)

**Summary:** `[<ProjectName>] - <Short description of the incorrect behavior>`

**Issue Type:** Bug
**Components:** `<bounded context / module>`
**Severity / Priority:** `<Highest | High | Medium | Low>`
**Story Points (Fibonacci):** `1 | 2 | 3 | 5 | 8` — 8 is the hard ceiling, only with recorded justification and approval; 13+ must be split (unknown cause → Spike first)

---

### Context / Bounded Context

Where the defect occurs (bounded context, module, capability) and when it started, if known.

### Problem

- **Steps to reproduce:**
  1. `<step>`
  2. `<step>`
- **Expected behavior:** `<what should happen>`
- **Actual behavior:** `<what happens instead>`
- **Environment / version:** `<app version, environment, browser/device>`
- **Evidence:** `<logs, screenshots, correlation IDs>`

### Objective

The correct behavior restored, with a regression test proving it.

### Ubiquitous Language

| Term | Meaning |
|---|---|
| `<Term>` | `<Definition, if relevant to the bug>` |

### Aggregates, Entities & Value Objects

- **Aggregate:** `<name>`
- **Entities / Value Objects involved:** `<names>`

### Business Rules

- **BR1:** `<invariant or rule that was violated>`

### Acceptance Criteria

- [ ] **AC1** — Given `<preconditions>`, when `<reproduction steps>`, then `<correct behavior>`.
- [ ] **AC2** — A failing automated test reproduces the defect before the fix.
- [ ] **AC3** — Existing related behavior remains unchanged.

### Technical Considerations

- **Root cause (if known):** `<analysis>`
- **Fix approach:** `<summary>`
- **Data repair needed:** `<yes/no — details>`
- **Observability:** `<log/metric/alert to add so this is detectable>`

### Out of Scope

- `<related improvements not required to fix this defect>`

### Dependencies & Risks

- **Dependencies:** `<...>`
- **Risks:** `<risk>` → `<mitigation>`

### Definition of Done

- [ ] Root cause identified and documented in the issue
- [ ] Fix merged into the target branch
- [ ] Regression test added and passing
- [ ] Acceptance Criteria verified
- [ ] Quality gate green (lint, format, tests, security)
- [ ] Code review approved
- [ ] Jira updated (status, links, comments)
