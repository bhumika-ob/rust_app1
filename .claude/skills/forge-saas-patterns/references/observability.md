# Observability, audit, flags

- Structured JSON logs (pino, structlog, zap): `level, msg, requestId, tenantId, userId, route, durationMs`. No PII, tokens or secrets — redact by key list.
- OpenTelemetry traces across HTTP, DB, queue; propagate trace context into jobs.
- RED metrics per endpoint (rate, errors, duration p50/p95/p99); USE for workers/queues; business metrics (signups, activations, MRR events).
- Health: `/healthz` (liveness), `/readyz` (dependencies).
- Error tracking (Sentry etc.) with release + tenant tags.
- Audit log table (append-only): `id, tenant_id, actor_id, actor_type, action, resource_type, resource_id, before, after, ip, user_agent, created_at`. Expose to tenant admins for enterprise plans.
- Feature flags (LaunchDarkly, Unleash, GrowthBook, OpenFeature): per-tenant targeting, kill switches for risky paths, remove flags after rollout.
- SLOs for critical journeys with alerting on burn rate, not on single errors.
