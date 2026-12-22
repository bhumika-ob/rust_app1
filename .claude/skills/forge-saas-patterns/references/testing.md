# Testing strategy

- Pyramid: many unit (pure logic, policies, validators), solid integration
  (API + real DB via Testcontainers or a test database, migrations applied),
  few e2e (Playwright) for core journeys.
- Name tests after acceptance criteria: `it("AC-3: member cannot delete project", ...)` so coverage of the spec is greppable.
- Each test owns its data (factories/builders), runs in a transaction or isolated schema, no order dependence, no sleeps (use fake timers / polling with timeout).
- Must-have suites for SaaS modules:
  - tenant isolation (cross-tenant read/write/list/search/export)
  - authz matrix (generated from the role table)
  - validation & error shape
  - idempotency & concurrency (parallel requests, duplicate webhooks)
  - migrations up/down on a populated DB
- Property-based tests (fast-check, Hypothesis) for money math, parsers,
  permission evaluation, state machines — this is where Rattle-proven
  properties are mirrored into production tests.
- Contract tests for external providers (record/replay or provider sandboxes); never hit live payment APIs in CI.
- E2E: stable selectors (`getByRole`, `data-testid`), seeded tenant per test, trace on failure.
- Coverage is a floor, not a goal: ≥90% lines on new code, 100% on policy and money code.
