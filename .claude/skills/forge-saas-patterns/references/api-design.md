# API design

- Contract first: OpenAPI 3.1 / GraphQL SDL / tRPC router types generated from
  schemas (zod, pydantic, valibot). One schema → validation + types + docs.
- Resource-oriented REST: `GET /v1/projects`, `POST /v1/projects`,
  `GET/PATCH/DELETE /v1/projects/{id}`. Plural nouns, kebab-case paths, camelCase JSON (or match repo).
- Status codes: 200/201/204; 400 validation; 401 unauthenticated; 403
  forbidden; 404 not found (also for other-tenant ids); 409 conflict; 422
  semantic; 429 rate limited (with `Retry-After`); 5xx never leaks internals.
- Error shape (RFC 9457 problem+json or repo standard):
  `{ "type", "title", "status", "detail", "code", "requestId", "errors": [{ "path", "message" }] }`
- Pagination: cursor-based (`?limit=50&cursor=...` → `{ data, nextCursor }`), max limit enforced, stable sort with tiebreaker id.
- Filtering/sorting via allow-listed fields only.
- Idempotency: `Idempotency-Key` header on POSTs with side effects; store key
  + request hash + response for 24h.
- Concurrency: optimistic locking with `version`/`updatedAt` + `If-Match` → 409/412.
- Mass assignment: explicit input DTOs; never spread request body into the ORM.
- Versioning: `/v1` prefix or header; additive changes only within a version; deprecation headers.
- Webhooks you send: signed (HMAC + timestamp), retries with backoff, event ids, replay endpoint.
- Long tasks: `202 Accepted` + job resource to poll or webhook on completion.
