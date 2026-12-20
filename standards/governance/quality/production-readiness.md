# Production Readiness and Operations

What a service needs before real users depend on it, and how it is kept healthy. Scale the effort to the impact: an internal tool needs less than a payment flow.

## Observability (MUST)

- Structured logs, metrics, and traces share a correlation ID across services and messages. Prefer OpenTelemetry.
- Measure latency, traffic, errors, and saturation, plus one business metric per critical flow (for example, payments captured per minute).
- Log levels: `Error` needs someone to act, `Warning` is abnormal but handled, `Information` is a relevant business event. Log an exception once, where it is handled.
- Audit relevant actions (who, what, when, tenant) separately from application logs.
- `/health/live` says the process runs; `/health/ready` says it can take traffic. Liveness never checks external dependencies.

## Objectives and alerts

- Critical flows **SHOULD** have a service level objective, such as 99.9% of captures succeed over 30 days. When the error budget is gone, reliability work comes before features.
- Alert on what users feel (errors, latency, stuck queues), not on every cause. With an objective, prefer [burn rate alerts](https://sre.google/workbook/alerting-on-slos/).
- Every alert **MUST** have an owner, an action, and a runbook link. Remove alerts nobody acts on.

## Backup and recovery (MUST)

- Define, per data store, how much data may be lost (RPO) and how long recovery may take (RTO).
- Backups are automatic, encrypted, monitored, and kept outside the failure domain of the primary.
- A backup counts only after a restore works. Test a restore at least every quarter and before the first release; record date and duration.

## Incidents

1. Mitigate first (rollback, disable the flag), investigate later.
2. One person coordinates and keeps a timeline; users are informed.
3. If personal data is involved, follow `governance/principles/privacy.md`.
4. Write a blameless postmortem (`postmortem-template.md`) for incidents that affected users or data. Its actions become tasks with an owner and a date.

## Feature flags

Use flags to separate deploy from release on risky changes. Each flag has an owner, a safe default, and a removal date; both states are tested, and the flag is removed after rollout.

## Checklist before the first production release

- [ ] Health checks, logs, metrics, and traces visible in the production tool
- [ ] Alerts for critical flows tested, with runbooks (`runbook-template.md`)
- [ ] Restore tested; RPO and RTO recorded
- [ ] Rollback tested, including database compatibility
- [ ] Timeouts, retries, limits, and graceful shutdown verified
- [ ] Expected load tested against a defined target
- [ ] Security checklist and threat model reviewed
- [ ] Personal data inventory and retention defined
- [ ] Secrets in a secret manager, with a rotation procedure
- [ ] Cost estimate and budget alert in place
- [ ] Internal and external documentation published
