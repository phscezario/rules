# Performance Principles

Performance work follows measure → hypothesize → change → verify. Premature optimization is forbidden; ignorance of obvious traps is not.

## Rules

- **MUST** define a measurable target before optimizing (latency p95/p99, throughput, memory, query count, bundle size).
- **MUST** measure in a representative environment with real or realistic data; keep a baseline.
- **MUST** fix algorithmic and data-access problems before micro-optimizing.
- **SHOULD** set performance budgets in CI for critical paths when feasible (bundle size, endpoint latency).

## Backend

- Avoid N+1 queries: eager-load or project only needed columns; verify with query logs/counters.
- Paginate every list endpoint; never return unbounded collections.
- Use indexes for real query patterns; review execution plans for hot queries.
- Async I/O all the way; never block threads (`.Result`, `.Wait()`, synchronous-over-async).
- Reuse connections and HTTP clients (`IHttpClientFactory`, pooled clients).
- Cache only with a clear invalidation strategy and key ownership; cache at the right layer.
- Use bounded channels/queues and backpressure for bursts.
- Stream large payloads/files instead of buffering fully in memory.

## Frontend

- Keep the initial bundle small; lazy-load routes and heavy components.
- Avoid unnecessary re-renders; memoize only when profiling shows a problem.
- Optimize images (modern formats, dimensions, lazy load below the fold).
- Debounce high-frequency events (search, resize, scroll).
- Measure Core Web Vitals; treat regressions as defects.

## Database

- Select only required columns; avoid `SELECT *` in production paths.
- Batch/bulk operations for large writes; keep transactions short.
- Avoid functions on indexed columns in `WHERE` clauses; use sargable predicates.

## Anti-patterns

- Optimizing without a measurement or target.
- Caching to hide a broken query design.
- Parallelizing everything and saturating the database.
- Micro-benchmarks presented as production evidence.
