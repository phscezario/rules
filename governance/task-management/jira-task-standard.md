# Jira Task Standard

> Status: Active · Playbook version: 1.0.0

This standard defines how tasks are written in Jira. It is tool-agnostic in spirit and Jira-specific in the adapter details (fields, types, links). The same content structure applies to GitHub Issues, Linear, or Azure DevOps.

A task is a contract: it states **where in the domain** the change lives, **what problem** it solves, **what outcome** is expected, and **how completion is verified**. If the task cannot be verified, it is not ready to be implemented.

## 1. Summary format

```text
[<ProjectName>] - <Title>
```

| Part | Rule |
|---|---|
| `<ProjectName>` | Short project/product name or Jira project key. Must be used consistently across every task of the project (e.g., `Payments` or `PAY`). |
| Separator | Exactly ` - ` (space, hyphen, space). |
| `<Title>` | Imperative verb + specific deliverable. No trailing period. One sentence. |
| No type prefixes | Do not write `Task:`, `[Bug]`, `Feature:` in the title — Jira issue type carries the type. |
| Length | Keep the whole summary under ~80 characters when possible. |

| Good | Bad | Why |
|---|---|---|
| `[Payments] - Implement refresh token rotation` | `[Payments] - Auth stuff` | Vague title, no deliverable |
| `[Payments] - Prevent duplicate transactions on retry` | `[Payments] - Fix bug` | No behavior described |
| `[Payments] - Add idempotency key to payment capture endpoint` | `[Payments] - Task: add idempotency key.` | Type prefix and trailing period |

## 2. Issue types

| Type | Use for | Must contain |
|---|---|---|
| **Story** | User-visible or business-facing increment | Context, Objective, Acceptance Criteria |
| **Task** | Technical enabler, refactor, chore, infrastructure | Context, Objective, Acceptance Criteria |
| **Bug** | Incorrect behavior in existing functionality | Steps to reproduce, Expected vs Actual, failing scenario in AC |
| **Spike** | Timeboxed investigation or decision | Question, timebox, expected output (ADR, PoC, recommendation) |
| **Epic** | Container for related stories/tasks | Outcome, scope boundaries; no implementation detail |

Every task must fit one type. Split mixed work (e.g., "refactor + new feature") into separate tasks linked together.

## 3. Description — DDD-based template

The description uses Domain-Driven Design fields so that the task describes **behavior and language**, not just code changes. Keep all eleven headings and write `N/A` when a field genuinely does not apply — this makes gaps visible during refinement.

```markdown
### Context / Bounded Context
### Problem
### Objective
### Ubiquitous Language
### Aggregates, Entities & Value Objects
### Business Rules
### Acceptance Criteria
### Technical Considerations
### Out of Scope
### Dependencies & Risks
### Definition of Done
```

| Field | What to write | Quality bar |
|---|---|---|
| **Context / Bounded Context** | Where the change lives (bounded context, module, capability), and the current behavior | A new developer can locate the area without asking |
| **Problem** | The pain, need, or gap and why it matters now | Explains motivation; evidence when available (metrics, ticket, incident) |
| **Objective** | Expected outcome in 1–3 sentences | Outcome, not solution steps |
| **Ubiquitous Language** | Terms created or changed, with definitions | Same terms later used in code, tests, and docs |
| **Aggregates, Entities & Value Objects** | Domain model elements touched or created; domain events when relevant | Names invariants and consistency boundaries; no anemic descriptions |
| **Business Rules** | Rules and invariants that must hold; reference IDs (`BR1`, `BR2`) | Each rule is testable or measurable |
| **Acceptance Criteria** | Testable conditions, preferably `Given / When / Then` | Covers happy path, edge cases, and failure cases; no vague "works well" |
| **Technical Considerations** | Contracts, events, data/migrations, security, observability, performance, compatibility | Only real constraints and impacts; avoid prescribing code structure |
| **Out of Scope** | What must not be done in this task | Prevents scope creep and misunderstanding |
| **Dependencies & Risks** | Blockers, other tasks/teams, uncertainty, mitigations | Every risk has a mitigation or owner |
| **Definition of Done** | Checklist that closes the task | Always includes tests, quality gate, review, docs |

### Acceptance Criteria rules

- Use `Given / When / Then` when behavior is stateful; checklists are acceptable for non-behavioral tasks (chores, docs).
- Each criterion is verification-ready and maps to at least one automated test when applicable.
- Include negative cases: invalid input, unauthorized access, empty state, concurrency, or failure of external dependencies as relevant.
- Do not hide technical tasks inside a business story — link a separate Task instead.

### DDD guidance

- **Strategic**: name the bounded context and the ubiquitous language explicitly. If a term changes meaning, say so.
- **Tactical**: identify the aggregate that protects each invariant. A business rule belongs to the aggregate that owns the consistency boundary.
- **Events**: if the change produces or consumes a domain/integration event, describe its name, payload contract, and versioning impact under Technical Considerations.
- **No over-modeling**: simple CRUD tasks still fill the fields; write "No new domain concepts" rather than inventing aggregates.

## 4. Jira field mapping

| Jira field | Standard |
|---|---|
| **Summary** | `[<ProjectName>] - <Title>` |
| **Issue Type** | Story, Task, Bug, Spike, or Epic (see section 2) |
| **Description** | DDD-based template (section 3) |
| **Epic Link / Parent** | Required for Stories and Tasks that belong to an epic |
| **Components** | The bounded context or module affected (e.g., `Payments`, `Identity`) |
| **Labels** | Optional, lowercase: `domain:<context>`, `type:enabler`, `needs-adr`, `tech-debt` |
| **Priority** | Business impact, not effort (table below) |
| **Story Points** | Fibonacci scale (`1, 2, 3, 5, 8`), assigned in refinement. **8 is the hard ceiling** and only allowed as an approved exception; `13+` must be split — see section 5. Spikes use timebox (days), not points |
| **Sprint** | Only after the task satisfies the Definition of Ready |
| **Linked Issues** | `blocks` / `is blocked by` / `relates to` when there is a real dependency |
| **Attachments / Links** | Diagrams, logs, ADRs, design docs, related PRs |

| Priority | Meaning |
|---|---|
| Highest | Production outage, data loss, security incident, or blocking the team |
| High | Critical path for the current sprint or an important deadline |
| Medium | Default priority |
| Low | Nice to have, no near-term impact |

## 5. Estimation — Fibonacci scale

All tasks are estimated with the **Fibonacci scale**: `1, 2, 3, 5, 8, 13, 21`. No other values are valid (no `4`, `6`, `7`, no hours, no days).

| Points | Size | Guidance |
|---|---|---|
| **1** | Trivial | Tiny, fully understood change (typo, config tweak, rename); no design decisions |
| **2** | Very small | Clear change in a single component with simple tests |
| **3** | Small | Standard task inside one bounded context; a few edge cases |
| **5** | Medium | Clear scope; touches more than one layer/component; meaningful tests |
| **8** | Large — **hard ceiling** | Only accepted in **extreme or very specific cases**, with recorded justification and approval |
| **13, 21** | Too large | **Never accepted.** Must be split before entering a sprint |

### Hard rule

- **A task with 8 or more points must be broken down** into smaller tasks.
- **8 points** is the maximum allowed and is an exception: it is accepted only in extreme or very specific cases, when the work genuinely cannot be split safely. The exception requires:
  1. a written justification in the issue (why splitting would break the deliverable, create an unsafe intermediate state, or is technically impossible);
  2. explicit approval during refinement (tech lead);
  3. linked follow-up tasks for any part that can be deferred.
- **13 points or more is never accepted**, no exceptions. The task stays out of the sprint until it is split.
- If, during execution, the remaining work is re-estimated at 8+ points, stop and split the task (or renegotiate scope with the requester) before continuing.

### What points measure

Relative size = **effort + complexity + uncertainty**, compared against previously completed reference tasks. Points are not a time conversion; do not estimate in hours or days. Spikes are the exception: they are timeboxed (e.g., 2 days) and do not receive Story Points. Bugs of unknown cause start as a Spike; after the root cause is known, the fix is estimated normally.

### How to split a task

- by **business rule / invariant** (one rule per task when independent);
- by **acceptance criterion** (each AC that delivers standalone value becomes a task);
- by **bounded context** (never mix contexts in one task);
- by **vertical slice** (thin end-to-end increment that can be merged and shipped);
- into an **enabler task** (refactor, migration, contract) plus a **feature task**, linked with `blocks` / `is blocked by`.

Child tasks follow the same summary format and template. The Epic/Parent holds the overall objective and links the children.

## 6. Definition of Ready

A task may enter a sprint only when:

- [ ] Summary follows `[<ProjectName>] - <Title>`.
- [ ] Issue type is correct and the task fits within one sprint.
- [ ] Context/Bounded Context, Problem, and Objective are clear.
- [ ] Ubiquitous Language and Business Rules are filled or explicitly `N/A`.
- [ ] Acceptance Criteria are testable and agreed with the requester.
- [ ] Out of Scope is explicit.
- [ ] Dependencies, blockers, and risks are recorded.
- [ ] Story Points estimated in Fibonacci (`1, 2, 3, 5, 8`). Tasks with 8+ points are split, or 8 has a recorded justification and approval; 13+ never enters the sprint. Spikes have a defined timebox.
- [ ] Relevant ADRs/design docs are linked.

## 7. Workflow

```text
Backlog → Ready (Refined) → In Progress → In Review → Done
```

| Status | Entry criteria |
|---|---|
| Backlog | Idea captured; may be incomplete |
| Ready | Satisfies Definition of Ready |
| In Progress | Branch created and assignee actively working; WIP limit respected |
| In Review | PR opened following the playbook; quality checks green |
| Done | All Acceptance Criteria verified and Definition of Done complete |

## 8. Branch, commit, and PR linkage

- **Branch**: `<prefix>/<JIRA-KEY>-<short-kebab-title>` — prefixes: `release`, `task`, `feat`, `fix`, `chore`, `hotfix`, `docs`, `refactor`, `spike`. In simple flow (small teams), every work branch uses `release/` (`release/PAY-123-refresh-token-rotation`); only `release/*` is treated as a release branch. In full Git Flow, ongoing tasks use `feat/`, `fix/`, `chore/`, `task/` (e.g., `feat/PAY-123-refresh-token-rotation`) and `release/<X.Y.Z>` is reserved for release stabilization. See `governance/workflows/branching-strategy.md`.
- **Commit**: Conventional Commits header with a mandatory prefix (`feat:`, `fix:`, `chore:`, `version:`, `breaking:`; extended types `docs:`, `style:`, `refactor:`, `perf:`, `test:`, `build:`, `ci:`, `revert:`), plus the Jira key in a trailer:

  ```text
  feat(auth): rotate refresh token on every use (PAY-123)

  Refs: PAY-123
  ```

- **PR title**: `<type>(<scope>): <summary> (<JIRA-KEY>)` — the prefix is mandatory and must be the first token, using the same types as commits (`feat:`, `fix:`, `chore:`, `version:`, `breaking:`). Example: `feat(payments): prevent duplicate capture on retry (PAY-123)`. Link the Jira issue in the PR description; commitlint validates the title.
- **Done rule**: Jira moves to Done only after the PR is merged, the quality gate is green, and ACs are verified.

## 9. Bug tasks

A Bug uses the same DDD template with these adaptations:

```markdown
### Context / Bounded Context
### Problem
- **Steps to reproduce:** 1. ...
- **Expected behavior:** ...
- **Actual behavior:** ...
- **Environment / version:** ...
- **Evidence:** logs, screenshots, correlation IDs
### Objective
### Business Rules
- **BR1:** Invariant or rule that was violated
### Acceptance Criteria
- [ ] AC1 — A failing test reproduces the bug (Given/When/Then)
- [ ] AC2 — The fix makes the test pass and preserves existing behavior
### Out of Scope
### Dependencies & Risks
### Definition of Done
```

If the defect reveals a missing or wrong business rule, update the Ubiquitous Language / Business Rules first and link the decision.

## 10. Spike tasks

A Spike must state: the **question** to answer, the **timebox** (e.g., 2 days), the **expected output** (ADR, PoC branch, recommendation with trade-offs), and the **decision owner**. A Spike does not produce production code and must be closed with the answer linked in the issue.

## 11. Anti-patterns

| Anti-pattern | Fix |
|---|---|
| Title only, empty description | Apply the template before moving to Ready |
| Solution prescribed without problem/outcome | Write Problem and Objective first; keep solutions under Technical Considerations |
| Untestable acceptance criteria ("works correctly") | Rewrite as Given/When/Then with observable outcomes |
| Giant task spanning multiple bounded contexts | Split by bounded context and link tasks |
| Missing Out of Scope | State what the task deliberately does not cover |
| Jira key missing in branch/PR | Rename branch; update PR title and commit trailer |
| Task with 8+ points without justification | Split into smaller tasks; 8 only as a justified, approved exception; 13+ never accepted |
| Estimating in hours/days or non-Fibonacci values (4, 6, 7) | Use Fibonacci points `1, 2, 3, 5, 8`; timeboxes apply to Spikes only |
| Hiding an exception split inside one task | Create child tasks linked with `blocks` / `is blocked by` |
