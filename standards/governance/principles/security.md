# Security Principles

Security is a mandatory quality attribute, not a feature added later.

## Core rules

- **MUST** validate all external input at system boundaries (HTTP, queues, files, CLI, third-party callbacks).
- **MUST** enforce authentication and authorization on every request; authenticate ≠ authorize.
- **MUST** protect secrets: no credentials, tokens, keys, or connection strings in source, logs, or client bundles. Use a secret manager/OIDC.
- **MUST** use parameterized queries/ORM binding; never concatenate SQL or shell commands with input.
- **MUST** apply least privilege to users, services, IAM roles, database accounts, and CI tokens.
- **MUST** use TLS for data in transit; encrypt sensitive data at rest.
- **MUST** keep dependencies updated and scan them in CI.
- **MUST** return generic authentication errors and avoid leaking stack traces or internal details.
- **SHOULD** apply rate limits and abuse protection on public endpoints.

## Data protection

- Collect and retain the minimum personal data needed; know where sensitive data lives.
- Never log personal data, tokens, passwords, or full card numbers; mask identifiers.
- Passwords are hashed with a modern adaptive algorithm (bcrypt/Argon2/PBKDF2 with strong parameters).
- Tokens are short-lived, scoped, and revocable; store refresh tokens securely.

## Web and API essentials

- Output encoding / context-aware escaping to prevent XSS; avoid `innerHTML` with untrusted content.
- CSRF protection for cookie-based sessions; SameSite cookies.
- Strict CORS allow-lists; no wildcard with credentials.
- Security headers (CSP where feasible, HSTS, `X-Content-Type-Options`).
- Idempotency keys for unsafe retried operations; limits on payload size and uploads.
- SSRF protection: allow-list outbound hosts when users influence URLs.

## Supply chain and CI/CD

- Pin CI actions by SHA for security-critical workflows; minimal `permissions`.
- Automate dependency updates (Dependabot or Renovate): security fixes promptly, the rest grouped weekly, always through CI.
- Enable secret scanning with push protection. A leaked secret is rotated, not only removed from history.
- Lock dependency versions; review new packages for maintenance and licenses.
- Never print secrets in logs; mask them; prefer OIDC over long-lived cloud keys.
- Build artifacts once and promote them; sign/tag releases.

## Threat modeling

Before building a feature that touches money, authentication, personal data, uploads, or a public endpoint, answer in the task or ADR:

1. What are we building, and where does untrusted data enter?
2. What can go wrong? Consider impersonation, tampering, denial of action, data exposure, unavailability, and privilege escalation.
3. What will we do about each risk: mitigate, accept with an owner, or remove?
4. Which test proves the mitigation works?

## Reporting and verification

Follow `governance/quality/security-checklist.md` before merging security-relevant changes. Known vulnerabilities become tracked tasks with severity and owner.
