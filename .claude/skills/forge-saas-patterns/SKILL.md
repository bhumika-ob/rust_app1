---
name: forge-saas-patterns
description: Senior-level reference for building B2B/B2C SaaS modules - multi-tenancy, auth and RBAC, billing and subscriptions, API design, data and migrations, background jobs, observability, security, testing, frontend, performance, and AI features (RAG, in-product agents, AI ops). Use when designing, implementing or reviewing any SaaS feature.
---

# SaaS engineering patterns

Load only the reference you need for the task at hand:

| Concern | File |
| --- | --- |
| Tenancy models, row-level security, tenant context propagation | [references/multi-tenancy.md](references/multi-tenancy.md) |
| Authentication, sessions, SSO, RBAC/ABAC, API keys | [references/auth-rbac.md](references/auth-rbac.md) |
| Plans, subscriptions, metering, webhooks, proration, entitlements | [references/billing.md](references/billing.md) |
| REST/GraphQL/tRPC contracts, errors, pagination, idempotency, versioning | [references/api-design.md](references/api-design.md) |
| Schema design, migrations, background jobs, outbox, caching | [references/data-and-jobs.md](references/data-and-jobs.md) |
| Logs, metrics, traces, audit logs, feature flags | [references/observability.md](references/observability.md) |
| OWASP Top 10 for SaaS, secrets, SSRF, uploads, rate limits | [references/security.md](references/security.md) |
| Test pyramid, tenant-isolation tests, e2e, property-based tests | [references/testing.md](references/testing.md) |
| Frontend architecture, state, forms, a11y, performance | [references/frontend.md](references/frontend.md) |
| AI on your own data: RAG, embeddings, vector search, retrieval evals | [references/ai-rag.md](references/ai-rag.md) |
| AI agents and tool calling inside the product | [references/ai-agents.md](references/ai-agents.md) |
| Running AI in production: tracing, cost, quotas, quality, safety | [references/ai-ops.md](references/ai-ops.md) |
| Native mobile apps (React Native, Expo, Flutter): structure, offline, push, store release, testing | [references/mobile.md](references/mobile.md) |
| Training models on your own machine (classic ML, local LoRA), evaluation, serving | [references/ml-training.md](references/ml-training.md) |

## Non-negotiables (apply everywhere)

1. **Tenant isolation is enforced in one place** (DB RLS or a repository layer
   that cannot be bypassed), never by remembering `WHERE tenant_id = ?`.
2. **Authorize on the server for every action**, with a central policy function.
3. **Validate at the boundary** with schemas; types flow from schemas.
4. **Money and side effects are idempotent** (idempotency keys, unique
   constraints, outbox pattern).
5. **Every state change that matters is auditable** (who, tenant, what, when, before/after).
6. **Fail closed.** Missing tenant, missing role, unknown plan → deny.
7. **Match the existing codebase first.** These patterns guide decisions; the
   repo's established conventions win unless they are unsafe.
