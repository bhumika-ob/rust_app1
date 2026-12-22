# 0000 — Project defaults

Date: 2026-12-22 · Status: accepted

- tenancy: shared DB + `tenant_id` on every tenant-owned table, with Postgres row-level security as a backstop
- auth: built-in Laravel for Rust session auth (existing `users` / `sessions` tables)
- billing: none yet — do not plan billing work until a provider is chosen
- database: PostgreSQL; cache/queue/session drivers: database (Redis and SQS available)
- rattle: auto
- rattle environment (2026-12-22): unsupported on this machine — bazelisk missing
  (x86_64, AVX2, 31 GiB RAM, gcc present). Verified-core logic gets invariants +
  property-based tests only. Install bazelisk (`npm i -g @bazel/bazelisk`) to enable.
