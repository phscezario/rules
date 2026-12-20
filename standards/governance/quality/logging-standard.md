# Logging Standard

Logs are structured events that explain what the system did, for whom, and why it failed. Someone on call must be able to answer those questions without reading the code. The format follows the [OpenTelemetry log data model](https://opentelemetry.io/docs/specs/otel/logs/data-model/), [W3C Trace Context](https://www.w3.org/TR/trace-context/), and the [OWASP Logging Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Logging_Cheat_Sheet.html).

## Anatomy of a log (MUST)

```json
{
  "timestamp": "2026-01-31T12:00:00.123Z",
  "severity": "ERROR",
  "eventName": "payment.capture.failed",
  "message": "Payment capture failed",
  "traceId": "4bf92f3577b34da6a3ce929d0e0e4736",
  "spanId": "00f067aa0ba902b7",
  "resource": {
    "service.name": "payments-api",
    "service.version": "1.4.0",
    "deployment.environment.name": "production"
  },
  "attributes": {
    "payment.id": "8f2c",
    "payment.provider": "acme",
    "payment.attempt": 3,
    "payment.duration_ms": 5012,
    "tenant.id": "t-42",
    "user.id": "u-17",
    "error.type": "timeout",
    "exception.type": "System.TimeoutException",
    "exception.stacktrace": "..."
  }
}
```

| Part | Filled by | Rule |
|---|---|---|
| Timestamp, severity, trace, span, resource | Library configuration | Never set by hand in a log call |
| Event name | Developer | Stable identifier used by searches, dashboards, and alerts |
| Message | Developer | Fixed, human-readable sentence |
| Attributes | Developer and request context | Everything that varies |

## Event names and attributes (MUST)

- Event name: `<entity>.<action>.<outcome>` in lowercase, `snake_case` inside each part: `payment.capture.completed`, `payment_method.update.rejected`. It never contains IDs or other variable data.
- Outcomes: `started` (long operations only), `completed`, `rejected` (a business rule said no), `failed` (something broke), `retried`, `skipped`.
- Use the [OpenTelemetry semantic conventions](https://opentelemetry.io/docs/specs/semconv/) when an attribute exists there: `http.request.method`, `http.response.status_code`, `http.route`, `error.type`, `exception.type`, `user.id`.
- Domain attributes: `<entity>.<field>`, the same name in every service. Units go in the name (`payment.duration_ms`).
- `error.type` has few, stable values (`timeout`, `validation`, `conflict`), so errors can be grouped.
- Every event is listed in the event catalog in `docs/internal/`: name, level, meaning, attributes, and alert. Renaming an event breaks dashboards and alerts; treat it as a contract change.

## Messages (MUST)

- English, one fixed sentence, entity first, past tense, no trailing period: `Payment captured`, `Payment capture failed`.
- Data goes in attributes, never concatenated or interpolated into the message.
- Say what happened, not where in the code.

| Bad | Good |
|---|---|
| `Error!` | `Payment capture failed` with `error.type`, `payment.id`, and the exception |
| `Entering CapturePayment` | Nothing; traces show that |
| `User joe@mail.com paid 50` | `Payment captured` with `user.id`, `payment.amount`, `payment.currency` |
| `Something went wrong, please check` | `Payment provider unavailable` with `payment.provider`, `payment.attempt` |

## Levels (MUST)

| Level | Meaning | Example | Production |
|---|---|---|---|
| `Critical` | The service cannot continue | Database migration failed at startup | Alert now |
| `Error` | An operation failed and someone must look | Capture failed after all retries | Alert by rate |
| `Warning` | Abnormal, but handled | Retry, fallback, rate limit reached | Watch the trend |
| `Information` | Relevant business or lifecycle event | Payment captured, service started | On |
| `Debug` | Detail for diagnosis | Provider response summary | Off, enabled temporarily by category |

- Expected refusals are not errors: invalid input is `Information`, a denied access is `Warning`.
- A request cancelled by the client is `Debug`.
- An exception is logged once, where it is handled, with the exception object. Do not log and rethrow.

## Where to log (MUST)

| Place | Event | Level |
|---|---|---|
| Startup and shutdown | Version, environment, target hosts, migrations applied | `Information` |
| HTTP entry | One event per request: route, status, duration | By status: 5xx `Error`, others `Information` |
| Use case (`Services/`) | Outcome of every operation that changes state | `Information`, `Warning`, or `Error` |
| External call (`Clients/`) | Failure, retry, open circuit: system, duration, attempt | `Warning`; `Error` when it gives up |
| Database | Slow query above the defined limit, concurrency conflict | `Warning` |
| Consumer | Processed, retried, dead-lettered: message ID, attempt, queue delay | `Information`, `Warning`, `Error` |
| Background routine | Started, completed with counts and duration, failed, skipped | `Information` or `Error` |
| Security | Sign-in success and failure, access denied, role or password changed, data export | `Information` or `Warning` |
| Unhandled exception | Central handler | `Error` |
| Frontend | See Frontend below | By event |

Do not log inside Domain (return a result or raise an event, and let the use case log), inside tight loops (log one summary with counts), or successful health checks.

## Correlation (MUST)

- Propagate `traceparent` on every HTTP call and message. Asynchronous work keeps the trace of whatever originated it.
- Add `tenant.id` and `user.id` once, as request context, so every log in the request carries them.
- Error responses return `traceId` (see `governance/architecture/api-design.md`), and the error screen shows it as a support code.

## What never goes in a log (MUST)

- Passwords, tokens, cookies, authorization headers, session IDs, keys, connection strings.
- Personal data (name, email, document, phone, address, card). Use internal IDs; see `governance/principles/privacy.md`.
- Full request or response bodies, and URLs with sensitive query values.

Redaction in the logger is a safety net, not permission. Values that come from users are always attributes in a structured format, with a size limit, which prevents forged log lines.

## Backend: .NET

Use `ILogger` with OpenTelemetry. Application code never depends on a vendor SDK.

```csharp
var serviceVersion = typeof(Program).Assembly.GetName().Version?.ToString();
var environmentName = builder.Environment.EnvironmentName.ToLowerInvariant();

builder.Services.AddOpenTelemetry()
    .ConfigureResource(resource =>
        resource
            .AddService("payments-api", serviceVersion: serviceVersion)
            .AddAttributes([new("deployment.environment.name", environmentName)]))
    .WithTracing(tracing =>
        tracing.AddAspNetCoreInstrumentation().AddHttpClientInstrumentation())
    .WithLogging(
        configureBuilder: null,
        configureOptions: options =>
        {
            options.IncludeScopes = true;
            options.IncludeFormattedMessage = true;
        })
    .UseOtlpExporter();
```

Declare events with `[LoggerMessage]`, one `Logging/<Feature>Logs.cs` file per feature in the project that logs. `[TagName]` comes from `Microsoft.Extensions.Telemetry.Abstractions` and gives the attribute its standard name.

```csharp
internal static partial class PaymentLogs
{
    [LoggerMessage(
        EventId = 1001,
        EventName = "payment.capture.completed",
        Level = LogLevel.Information,
        Message = "Payment captured")]
    public static partial void PaymentCaptured(
        this ILogger logger,
        [TagName("payment.id")] Guid paymentId,
        [TagName("payment.duration_ms")] long durationMs);

    [LoggerMessage(
        EventId = 1002,
        EventName = "payment.capture.failed",
        Level = LogLevel.Error,
        Message = "Payment capture failed")]
    public static partial void PaymentCaptureFailed(
        this ILogger logger,
        Exception exception,
        [TagName("payment.id")] Guid paymentId,
        [TagName("error.type")] string errorType);
}
```

## Backend: Node

Use `pino`, with `@opentelemetry/instrumentation-pino` adding the trace fields. `console.*` is blocked in application code with the ESLint rule `'no-console': 'error'`.

```ts
import pino from 'pino';

export const logger = pino({
  level: process.env.LOG_LEVEL ?? 'info',
  messageKey: 'message',
  timestamp: pino.stdTimeFunctions.isoTime,
  base: {
    'service.name': 'payments-api',
    'service.version': process.env.APP_VERSION,
    'deployment.environment.name': process.env.APP_ENV,
  },
  formatters: {
    level(label) {
      return { severity: label.toUpperCase() };
    },
  },
  redact: ['password', 'token', 'authorization', 'cookie', '*.password', '*.token', '*.authorization', '*.cookie'],
});
```

```ts
logger.info({ eventName: 'payment.capture.completed', 'payment.id': payment.id }, 'Payment captured');
logger.error({ eventName: 'payment.capture.failed', 'payment.id': payment.id, err: error }, 'Payment capture failed');
```

## Frontend

The browser never sends logs directly to the logging tool. It sends batches to our ingest endpoint, which validates and enriches them before logging.

```text
Component / hook -> shared/logging -> POST /v1/client-logs -> validate, enrich, limit -> logger -> collector
```

### What the frontend logs (MUST)

| Event | Level | Attributes |
|---|---|---|
| `app.error.unhandled`, `app.promise.unhandled` | `error` | `exception.*`, `app.route` |
| `app.render.failed` (error boundary) | `error` | `exception.*`, component, `app.route` |
| `http.request.failed` (network, timeout, 5xx) | `error` | Method, route template, status, duration, `traceId` |
| `app.chunk.failed` (old version after a deploy) | `warn` | `service.version` |
| `<entity>.<action>.completed` or `failed` in critical journeys | `info` or `error` | Domain IDs, duration |
| `app.web_vitals.reported` | `info` | LCP, INP, CLS, `app.route` |

Do not log clicks, keystrokes, form values, or renders. Product analytics is another tool, with its own consent rules.

### Client logger (MUST)

- One module, `shared/logging/`, is the only place that sends logs. Components never call `console.*`.
- Send in batches: by size, by time, and when the page is hidden. Limit the queue, and never let a logging failure affect the user or create another log.
- Every log carries the app version, the route template (`/payments/:id`, not the real URL), and a random session ID unrelated to authentication.

```ts
type Severity = 'info' | 'warn' | 'error';
type Attributes = Record<string, string | number | boolean>;
type ClientLog = {
  timestamp: string;
  severity: Severity;
  eventName: string;
  message: string;
  traceId?: string;
  attributes: Attributes;
};

const MAX_BATCH = 20;
const MAX_QUEUE = 100;
const FLUSH_INTERVAL_MS = 10_000;

export function createClientLogger(endpoint: string, context: Attributes) {
  let queue: ClientLog[] = [];

  async function flush(): Promise<void> {
    while (queue.length > 0) {
      const logs = queue.slice(0, MAX_BATCH);
      queue = queue.slice(MAX_BATCH);

      try {
        await fetch(endpoint, {
          method: 'POST',
          headers: { 'content-type': 'application/json' },
          body: JSON.stringify({ context, logs }),
          keepalive: true,
        });
      }
      catch {
        return;
      }
    }
  }

  function log(
    severity: Severity,
    eventName: string,
    message: string,
    attributes: Attributes = {},
    traceId?: string,
  ): void {
    if (queue.length >= MAX_QUEUE) {
      return;
    }

    queue.push({ timestamp: new Date().toISOString(), severity, eventName, message, traceId, attributes });

    if (severity === 'error' || queue.length >= MAX_BATCH) {
      void flush();
    }
  }

  function start(): void {
    setInterval(() => {
      void flush();
    }, FLUSH_INTERVAL_MS);
    document.addEventListener('visibilitychange', () => {
      if (document.visibilityState === 'hidden') {
        void flush();
      }
    });
  }

  return { log, flush, start };
}
```

### Ingest endpoint (MUST)

`POST /v1/client-logs` is public input: treat it as hostile.

- Returns `202` without waiting for the logging tool; `400` for an invalid format, `413` above the size limit, `429` above the rate limit.
- Validates against a schema: known severities, allowed event names and attributes, at most 20 logs and 64 KB per request, truncated strings. Unknown attributes are dropped.
- Rate limits by IP address and session. Accepts anonymous calls, because sign-in screens also fail.
- The server decides what the client cannot be trusted with: reception time, `user.id` and `tenant.id` from the session, and `service.name` from an allow-list. The client timestamp is kept as a separate attribute.
- Applies the same redaction as the backend, and records the app as its own service (`payments-web`), so client and server errors never mix.
- Never raises a `Critical`. Alerts use the rate of client errors per version, not single events.
- Production source maps are uploaded to the error tool by the pipeline, and are never public.

A ready-made browser SDK (OpenTelemetry, Grafana Faro, Sentry) may replace the client logger through an ADR; event names, privacy, and ingest rules stay the same.

## Pipeline, retention, and cost

- Hosted services export through OTLP to a collector, which handles routing, sampling, and redaction. Changing tools does not change application code.
- Never collect the same log twice (OTLP and container output).
- Locally, run an OTLP viewer such as the Aspire Dashboard in the infrastructure Compose file.
- Production runs at `Information`, with framework categories at `Warning`. Never sample `Error`, security, or audit events.
- Default retention: 30 days for application logs. Security and audit periods are defined per product with legal support, in restricted storage.
- A failure in the logging tool never stops the application.

## Tests and review

- [ ] Every changed use case, consumer, routine, and client logs its outcome
- [ ] Events follow the naming rule and are in the catalog
- [ ] A test asserts event name, level, and key attributes for critical events
- [ ] A test proves that redaction hides secrets
- [ ] The ingest endpoint has tests for invalid schema, size, and rate limits
- [ ] One failed request can be followed from screen to database with a single `traceId`
