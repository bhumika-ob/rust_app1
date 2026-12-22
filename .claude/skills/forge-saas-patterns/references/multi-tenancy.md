# Multi-tenancy

## Choose a model
| Model | Use when | Cost |
| --- | --- | --- |
| Shared DB, `tenant_id` column + RLS | Default for most SaaS; thousands of tenants | Lowest ops; needs strict enforcement |
| Schema per tenant | Tens–hundreds of tenants, per-tenant customization | Migrations fan out |
| Database per tenant | Enterprise isolation/data residency contracts | Highest ops; pooled connection pain |

Hybrid is common: pooled for SMB, dedicated for enterprise. Hide it behind a
`TenantConnectionResolver`.

## Enforcement (shared DB)
- Every tenant-owned table: `tenant_id NOT NULL`, FK to tenants, part of
  composite indexes (`(tenant_id, created_at)`), part of unique constraints
  (`UNIQUE (tenant_id, slug)`).
- Postgres RLS:
  ```sql
  ALTER TABLE projects ENABLE ROW LEVEL SECURITY;
  ALTER TABLE projects FORCE ROW LEVEL SECURITY;
  CREATE POLICY tenant_isolation ON projects
    USING (tenant_id = current_setting('app.tenant_id')::uuid)
    WITH CHECK (tenant_id = current_setting('app.tenant_id')::uuid);
  ```
  Set `SET LOCAL app.tenant_id = $1` inside each request transaction. The app
  DB role must not be the table owner or `BYPASSRLS`.
- Without RLS: a repository/ORM layer that injects the tenant filter and
  makes un-scoped queries impossible (e.g. Prisma client extension, Drizzle
  wrapper, SQLAlchemy `do_orm_execute` event). Raw SQL requires review.

## Tenant context
- Resolve tenant once per request (subdomain, header, token claim, path) in
  middleware → put it in request context (AsyncLocalStorage / contextvars).
- Never trust a `tenantId` from the request body for authorization.
- Background jobs carry `tenant_id` in the payload and re-establish context.
- Caches keys are prefixed with tenant: `t:{tenantId}:...`.
- Files in object storage under `tenants/{tenantId}/...` with signed URLs.
- Search indexes filter by tenant at query time (or per-tenant index).

## Tests that must exist
- User in tenant A cannot list/read/update/delete tenant B resources (404, not 403, to avoid enumeration).
- Creating a resource ignores a forged `tenant_id` in the body.
- Background job for tenant A cannot touch tenant B rows.
