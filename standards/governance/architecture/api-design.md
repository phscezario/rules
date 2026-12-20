# API Design

Applies to every HTTP API. The contract is a product: consumers depend on it, so it changes deliberately.

## Resources and methods (MUST)

- Plural nouns in kebab-case (`/v1/payment-methods/{id}`); at most one nested level. Actions that are not CRUD use a verb sub-resource: `POST /v1/payments/{id}/capture`.
- `GET` never changes state. `PUT` and `DELETE` are idempotent.
- JSON fields in `camelCase`; dates in ISO 8601 UTC (`2026-01-31T12:00:00Z`); enums as strings; money as a decimal string or minor units plus currency, never floating point.
- Expose opaque IDs when a sequential ID would reveal volume or ease enumeration.

## Status codes

| Code | Use |
|---|---|
| `200`, `201`, `202`, `204` | Read or update, created (with `Location`), accepted for async work, no body |
| `400` | Malformed or invalid input |
| `401`, `403` | Not authenticated, not allowed |
| `404` | Does not exist, or the caller must not know it exists |
| `409`, `412` | State conflict, failed `If-Match` |
| `429` | Rate limited (with `Retry-After`) |
| `500`, `503` | Unexpected failure, temporarily unavailable |

## Errors (MUST)

Use Problem Details ([RFC 9457](https://www.rfc-editor.org/rfc/rfc9457)) with `application/problem+json`:

```json
{
  "type": "https://example.com/problems/payment-already-captured",
  "title": "Payment already captured",
  "status": 409,
  "detail": "Payment 8f2c was captured earlier.",
  "instance": "/v1/payments/8f2c/capture",
  "traceId": "00-4bf92f3577b34da6"
}
```

- `type` is stable: clients branch on it, never on `title` or `detail`.
- Validation errors add an `errors` member listing the messages per field.
- Never return stack traces, SQL, or internal host names.

## Collections (MUST)

- Every list is paginated with a default and a maximum page size. Prefer cursor pagination for large or fast-changing data.
- Filters and sort fields come from an allow-list. Ordering is stable (add a unique tiebreaker).

## Idempotency and retries

- `POST` operations with financial or irreversible effects **MUST** accept an `Idempotency-Key`: the same key and payload return the original result; the same key with another payload returns an error.
- Long operations return `202` with a status resource instead of holding the connection.

## Versioning and deprecation (MUST)

- Version in the path (`/v1`). A new major version only for breaking changes.
- Not breaking: new endpoint, new optional input, new output field. Breaking: removing or renaming a field, changing a type or meaning, making an input required.
- Retire in steps: announce, send the `Deprecation` header ([RFC 9745](https://www.rfc-editor.org/rfc/rfc9745)) and `Sunset` ([RFC 8594](https://www.rfc-editor.org/rfc/rfc8594)), measure remaining use, then remove.

## Contract (MUST)

- OpenAPI is generated from code and published with examples and error responses.
- CI fails on an unintended breaking change (contract diff or snapshot test).
- Frontend types are generated from the contract when the stack allows it, not typed by hand.
