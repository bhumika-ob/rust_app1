# Billing, subscriptions, metering

- Use a billing provider (Stripe, Paddle, Chargebee, Razorpay, Lemon Squeezy).
  The provider is the source of truth for invoices/payments; your DB mirrors
  subscription state for fast entitlement checks.
- Tables: `plans`, `prices`, `subscriptions (tenant_id, provider_sub_id, status, current_period_end, plan_id)`,
  `entitlements` (derived), `usage_events` (append-only), `billing_events` (webhook log).
- **Webhooks**: verify signature; store raw event with unique `provider_event_id`
  (dedupe); process async and idempotently; handle out-of-order events by
  comparing provider timestamps/versions; return 2xx fast.
- Status machine: `trialing → active → past_due → canceled/unpaid`, plus
  `paused`. Grace period on `past_due`. Model it as an explicit state machine.
- Metering: record usage as immutable events with idempotency key; aggregate
  per period; report to provider in batches; reconcile daily.
- Money: integer minor units + currency code. Never floats. Round once, at the end, with a documented rule.
- Proration, upgrades/downgrades: let the provider compute when possible; if
  you compute, it is a **verified-core candidate** (prove: total never
  negative, sum of prorated parts equals full-period price, idempotent).
- Taxes (GST/VAT): provider tax engine; store tax IDs; show tax on invoices.
- Dunning emails, card-update flow, invoice history, cancel/downgrade at period end.
- Tests: webhook replay, duplicate delivery, out-of-order delivery, signature failure, plan-limit enforcement.
