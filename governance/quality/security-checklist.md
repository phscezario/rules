# Security Checklist

Use this checklist for every PR touching authentication, authorization, data access, external input, file upload, or infrastructure. Security findings are always `[blocking]`.

## Input and output

- [ ] All external input validated at the boundary (type, size, range, format, allow-list where possible).
- [ ] Payload size limits, pagination limits, and file upload restrictions enforced.
- [ ] Output encoded for its context (HTML, attribute, URL, JS, SQL); no `innerHTML` with untrusted content.
- [ ] Parameterized queries or ORM bindings only; no string-concatenated SQL/shell/commands.
- [ ] User-influenced URLs validated against SSRF allow-lists; redirects restricted.
- [ ] Error responses do not leak stack traces, SQL, internal paths, or secrets.

## Authentication and authorization

- [ ] Every endpoint/handler enforces authentication when required and authorization for the specific resource/action (object-level checks, not only role-level).
- [ ] Tenant/user isolation verified: one tenant cannot read/modify another tenant's data.
- [ ] Tokens are short-lived, validated (signature, issuer, audience, expiry), and revoked on logout/rotation where applicable.
- [ ] Passwords hashed with bcrypt/Argon2/PBKDF2 and strong parameters.
- [ ] Sensitive operations protected against CSRF, replay, and abuse (rate limits, idempotency keys).
- [ ] CORS restricted to explicit origins; no wildcard with credentials.

## Secrets and configuration

- [ ] No secrets, tokens, keys, or connection strings in source, tests, logs, CI files, or client bundles.
- [ ] `.env*` files (except `.env.example`) and certificates are gitignored.
- [ ] Secrets come from a secret manager/environment/OIDC; rotation path exists.
- [ ] Debug/diagnostic endpoints disabled or protected in production.

## Data protection and logging

- [ ] Logs mask tokens, passwords, personal data, and card/account identifiers.
- [ ] Sensitive data encrypted in transit (TLS) and at rest; retention minimized.
- [ ] Audit trail for security-relevant actions where required.
- [ ] No personal data sent to third parties without necessity/consent.

## Dependencies and supply chain

- [ ] New dependencies reviewed (maintenance, license, popularity, transitive size); lockfile committed.
- [ ] Vulnerability scan clean or exceptions documented with owner/expiry.
- [ ] CI workflows use minimal `permissions` and pinned actions (SHA for security-critical workflows).
- [ ] Container images pinned by tag/digest, run as non-root, minimal base image.

## Infrastructure

- [ ] Least-privilege IAM policies/service accounts; no broad wildcard permissions.
- [ ] Network exposure intentional (public ingress, security groups, firewall rules reviewed).
- [ ] State files, kubeconfigs, and credentials are not in git.
- [ ] Cloud resources tagged/owned; secrets referenced from secret stores, not plaintext YAML.
