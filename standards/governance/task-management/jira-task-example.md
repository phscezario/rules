# Jira Task — Filled Example

This is a complete example of a Story written with the Jira Task Standard.

---

**Summary:** `[Payments] - Prevent duplicate payment capture on retry`

**Issue Type:** Story
**Epic:** `PAY-10 — Payments Reliability`
**Components:** `Payments`
**Labels:** `domain:payments`, `idempotency`
**Priority:** High
**Story Points:** 5

---

## Context / Bounded Context

**Payments** bounded context, checkout flow. When the payment gateway times out, the client retries `POST /payments/{id}/capture`. Today the retry can create a second charge for the same order.

## Problem

Network timeouts after the gateway processes a capture cause duplicate charges when clients retry. In the last 30 days, 14 support tickets were related to duplicate charges, requiring manual refunds.

## Objective

A capture request retried with the same idempotency key produces exactly one charge and returns the original capture result.

## Ubiquitous Language

| Term | Meaning |
|---|---|
| **Capture** | Act of collecting an authorized payment from the customer |
| **Idempotency Key** | Client-supplied unique value identifying one logical capture attempt |
| **Payment** | Aggregate representing a payment intent and its state transitions |

## Aggregates, Entities & Value Objects

- **Aggregate:** `Payment` — owns the state machine and the one-capture-per-payment invariant.
- **Entities:** `Payment`, `CaptureAttempt`
- **Value Objects:** `IdempotencyKey`, `Money`, `PaymentId`
- **Domain Events:** `PaymentCaptured` (emitted only on the first successful capture)

## Business Rules

- **BR1:** A `Payment` in state `Authorized` can transition to `Captured` at most once.
- **BR2:** Two capture requests with the same `IdempotencyKey` for the same `Payment` must return the same result and never call the gateway twice.
- **BR3:** Reusing an `IdempotencyKey` with a different payload must be rejected with `409 Conflict`.

## Acceptance Criteria

- [ ] **AC1** — Given an authorized payment, when capture is requested with key `K1`, then one charge is created and `PaymentCaptured` is emitted.
- [ ] **AC2** — Given a successful capture with key `K1`, when the same request is retried with `K1`, then the original response is returned and no new charge is created.
- [ ] **AC3** — Given a capture with key `K1`, when key `K1` is reused with a different amount, then the API returns `409 Conflict`.
- [ ] **AC4** — Given a gateway timeout on the first attempt, when the client retries with the same key, then the operation is completed without duplicating the charge.

## Technical Considerations

- **Contracts / APIs:** `POST /payments/{id}/capture` accepts header `Idempotency-Key`; response body unchanged.
- **Events / Messaging:** `PaymentCaptured` payload must include `captureId`; consumers remain compatible.
- **Data & migrations:** new `capture_attempts` table with unique index on `(payment_id, idempotency_key)`.
- **Security:** key is scoped per authenticated merchant; no sensitive data in logs.
- **Observability:** metric `payments_capture_idempotent_replay_total`; warn log on key conflict.
- **Compatibility:** header optional for 30 days (feature flag `payments.idempotency`), then required.

## Out of Scope

- Idempotency for refunds and cancellations.
- Changes to the payment gateway integration.

## Dependencies & Risks

- **Dependencies:** `PAY-98 — Add feature flag client support`.
- **Risks:** concurrent requests with the same key → unique index plus retry-on-conflict; extensive migration on a large table → online migration.

## Definition of Done

- [ ] Implementation complete and merged into the target branch (`master` or `develop`)
- [ ] All Acceptance Criteria verified
- [ ] Unit and integration tests added and passing
- [ ] Quality gate green (`lint`, `format`, `test`)
- [ ] Code review approved
- [ ] API documentation updated; ADR recorded for the idempotency strategy
- [ ] No secrets or new vulnerabilities introduced
- [ ] Jira updated with PR link

---

**Branch:** `release/PAY-123-prevent-duplicate-payment-capture` (simple flow) or `feat/PAY-123-prevent-duplicate-payment-capture` (full Git Flow)
**PR title:** `feat(payments): prevent duplicate capture on retry (PAY-123)`
**Commit prefix:** `feat:`
**Commit trailer:** `Refs: PAY-123`
