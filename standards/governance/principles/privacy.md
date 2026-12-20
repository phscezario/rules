# Privacy and Personal Data

Engineering rules for products that handle personal data, based on the Brazilian LGPD ([Law 13.709/2018](https://www.planalto.gov.br/ccivil_03/_ato2015-2018/2018/lei/l13709.htm)). This is not legal advice: purpose, legal basis, and retention periods are decided by the product owner with legal support.

## By design (MUST)

- Collect a field only when a documented purpose needs it. Sensitive data (health, biometrics, religion, and similar) needs explicit approval first.
- Keep a data inventory in `docs/internal/`: field, purpose, legal basis, where it is stored, who receives it, retention. Article 37 requires records of processing operations.
- Never put personal data in logs, URLs, analytics, error trackers, or test fixtures.
- Development and staging use synthetic or anonymized data.
- Sending personal data to a new third party, including AI services, needs approval and an inventory update.

## Data subject rights

Design for these requests from the start (Article 18):

| Right | What the system needs |
|---|---|
| Confirmation and access | Find everything about a person by identifier; a complete statement is due within 15 days (Article 19) |
| Correction | Edit flow that reaches copies and integrations |
| Anonymization, blocking, or deletion | Routine that covers database, files, search indexes, caches, and third parties |
| Portability | Export in a structured format |
| Information on sharing | List of recipients, taken from the inventory |
| Consent revocation | Consent stored with date, version, and purpose; revoking is as easy as granting |

Verify the identity of the requester, and log the request and its outcome.

## Retention and deletion (MUST)

- Every category of personal data has a retention period and an automatic routine that applies it.
- When processing ends, data is deleted unless an Article 16 exception applies, such as a legal obligation. Record which one.
- Backups expire on schedule, and a restore reapplies deletions made after the backup.

## Incidents

When an incident with personal data may cause relevant risk or harm, the controller notifies the ANPD and the affected people within three business days of learning that personal data was affected. Incident records, including those not reported, are kept for at least five years ([ANPD Resolution 15/2024](https://www.in.gov.br/en/web/dou/-/resolucao-cd/anpd-n-15-de-24-de-abril-de-2024-556243024)). Escalate immediately; the decision to notify is not an engineering decision.
