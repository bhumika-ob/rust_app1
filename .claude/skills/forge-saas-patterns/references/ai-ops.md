# Running AI features in production: monitoring, cost, quality, safety

## Provider layer
- One internal interface (`generate`, `stream`, `embed`) with adapters per
  provider/model; model names in config, not code. Fallback model on errors
  or timeouts; retries with backoff only for safe-to-retry calls.
- Verify current model names, prices and limits from official docs at build
  time (tech-researcher) — never from memory.

## Tracing & observability
- Trace every AI call: tenant, user, feature, model, prompt version, input/
  output tokens, latency, cost, tool calls, errors. Use OpenTelemetry GenAI
  conventions or an LLM observability tool (e.g. Langfuse, Helicone, Braintrust
  — tech-researcher picks; self-hosting matters for data residency).
- Redact PII and secrets before logging prompts/outputs; configurable
  retention; never log other tenants' data together.
- Dashboards: requests, error rate, p95 latency, cost per day, cost per tenant
  and per feature, eval scores over time.

## Cost control
- Meter tokens per tenant/feature into the usage table; enforce plan quotas
  (soft warning, then hard stop) and surface usage in the billing UI.
- Cheapest model that passes evals for each task; route hard cases up.
- Prompt caching for long shared prefixes; response caching for repeat
  requests (key on normalised input + prompt version + model).
- Cap max output tokens; batch offline jobs.

## Quality over time
- Prompts are versioned files; a prompt change runs the eval suite in CI and
  is rolled out behind a flag (A/B when the outcome metric matters).
- Collect user feedback (thumbs, edits made to AI output) and sample failures
  into the eval set.
- Re-run evals when the provider updates a model; pin versions where possible.

## Safety & compliance
- Input/output moderation for user-generated or published content.
- Prompt-injection defences (see ai-agents.md / ai-rag.md).
- Disclose AI-generated content where appropriate; let users edit before
  publishing.
- Data processing terms: check provider data retention/training policies and
  regional requirements (GDPR, India DPDP); offer a tenant-level AI opt-out.
