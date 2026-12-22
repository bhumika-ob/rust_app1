# Data, migrations, jobs, caching

## Schema
- UUIDv7/ULID primary keys (sortable, non-enumerable). `created_at`, `updated_at`, optional `deleted_at`.
- Constraints in the DB (NOT NULL, FK, CHECK, UNIQUE) — not just in code.
- Enums as lookup tables or check constraints; JSONB only for truly schemaless data.

## Migrations (zero-downtime: expand → migrate → contract)
1. Expand: add nullable column / new table / new index `CONCURRENTLY`.
2. Deploy code that writes both, reads old.
3. Backfill in batches (idempotent, resumable, throttled).
4. Switch reads; add NOT NULL / constraints (`NOT VALID` then `VALIDATE`).
5. Contract: drop old column in a later release.
Every migration has a down path or a written reason why not. Never rename a column in place on a hot table.

## Transactions & consistency
- Keep transactions short; no network calls inside them.
- Outbox pattern: write domain change + `outbox` row in one transaction; a
  relay publishes events. Consumers are idempotent (processed-event table).

## Background jobs
- Queue: BullMQ, Sidekiq, Celery, Temporal/Inngest/Trigger.dev for workflows.
- Jobs carry ids not objects; re-load state; idempotent; bounded retries with
  exponential backoff + jitter; dead-letter queue; per-tenant concurrency limits (noisy neighbours).
- Scheduled jobs use a lock (one runner) and are safe to run twice.

## Caching
- Cache-aside with TTL; tenant-prefixed keys; invalidate on write; never cache authorization decisions longer than role-change latency allows.
- N+1: use dataloaders / joins / `include`; check query counts in tests for list endpoints.
