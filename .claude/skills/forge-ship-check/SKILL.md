---
name: forge-ship-check
description: Production-readiness checklist for a SaaS module (tests, security, tenancy, migrations, observability, performance, docs). Use before declaring any feature done or before a release.
---

# saas-forge: ship check

Check each item against the actual code and command output. Mark ✅, ❌ (with
file:line), or N/A (with one-line reason). Any ❌ blocks shipping.

## Correctness
- [ ] Every acceptance criterion maps to ≥1 passing automated test (list them).
- [ ] Lint, format, typecheck, unit, integration, e2e: all green (paste summary).
- [ ] New code coverage ≥ 90% lines (or justified).
- [ ] Error paths tested: validation, not found, conflict, forbidden, upstream failure.

## Security & tenancy
- [ ] Every query on tenant-owned data is scoped by tenant (RLS or enforced repository layer).
- [ ] Cross-tenant access test exists and passes.
- [ ] Authorization checked server-side on every route/action; role matrix tested.
- [ ] Input validated at the boundary with a schema (zod/pydantic/etc); output does not leak internal fields.
- [ ] No secrets in code, logs or client bundles; new secrets in `.env.example` only as names.
- [ ] Rate limiting on public and auth-sensitive endpoints; idempotency keys on money/side-effect mutations.
- [ ] Audit log entries for security-relevant and billing-relevant actions.
- [ ] Dependencies added are maintained, licensed compatibly, and have no known critical CVEs.

## Data
- [ ] Migrations are forward + backward safe, tested on a copy, no long table locks on large tables.
- [ ] Indexes exist for new query patterns; no N+1 queries.
- [ ] PII identified; retention/deletion path exists (GDPR/DPDP delete-my-data).

## Operability
- [ ] Structured logs with request id + tenant id (no PII in logs).
- [ ] Metrics/traces for new endpoints and background jobs; failures alert-able.
- [ ] Background jobs are idempotent and retry-safe with dead-letter handling.
- [ ] Risky behaviour behind a feature flag; rollback plan written.
- [ ] Performance budget met (e.g. p95 API < 300 ms at expected load) or measured and reported.

## Frontend (if any)
- [ ] Loading, empty, error and permission-denied states.
- [ ] Accessible: labels, keyboard navigation, focus, contrast (WCAG 2.2 AA).
- [ ] No layout shift or unbounded lists; pagination/virtualization where needed.
- [ ] Matches the approved UI design/prototype; screenshots at 390 / 820 / 1440 px reviewed (incl. dark mode).
- [ ] ux-evaluator rubric: every criterion at or above threshold; zero serious/critical axe violations.
- [ ] Mobile Lighthouse on key public pages: LCP < 2.5 s, CLS < 0.1.
- [ ] Persona journeys completed without help (first-time user, heavy-data user, mobile guest).

## Outcome
- [ ] Spec has success metrics with targets and delight goals.
- [ ] Every success-metric step is tracked by an analytics event (no PII), verified firing.
- [ ] product-evaluator verdict SHIP; every outcome criterion at or above threshold.
- [ ] Competitive bar met: on par on table stakes, better on ≥ 1 differentiator.
- [ ] Feedback touchpoint exists; rollout plan (flag / % rollout) and the dashboard to watch are written down.

## Docs
- [ ] Module README / docs page, API docs (OpenAPI) updated, CHANGELOG entry.
- [ ] `.forge/` progress, features.json and report updated.
