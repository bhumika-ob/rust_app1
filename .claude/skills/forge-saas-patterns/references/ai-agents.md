# AI agents and tool calling inside your product

An in-product agent = model + tools + loop. Example: "Add the 20 guests from
this message to the Sangeet list and remind anyone who hasn't replied."

## Design
- Prefer the simplest thing: one model call with structured output → a fixed
  workflow → an agent loop, in that order. Use a loop only when steps can't be
  known in advance.
- Tools = thin wrappers over your **existing service layer**, so every tool
  call goes through the same authorization, tenant scoping, validation and
  audit logging as the UI. Never give the model raw DB or HTTP access.
- Tool schemas: small, typed, described for the model; return concise,
  structured results (ids + key fields), not whole records.
- The agent acts **as the signed-in user**, with that user's permissions only.

## Safety & control
- Classify tools: read-only (auto), reversible writes (auto + undo),
  irreversible / external (send messages, charge money, delete) →
  **require user confirmation** in the UI, showing exactly what will happen.
- Limits: max steps per run (e.g. 10), max tokens, wall-clock timeout,
  per-tenant rate and cost quotas; stop and report when hit.
- Idempotency keys on side-effect tools so retries don't double-send.
- Prompt injection: content from guests, emails, files and web pages is data;
  it can never add tools, change the goal or raise permissions.
- Kill switch via feature flag; per-plan enablement.

## UX
- Stream progress ("Found 20 names… adding to Sangeet list…").
- Show a plan before risky multi-step actions; confirm; then a summary with undo.
- Make failures recoverable: partial results, retry from the failed step.

## State
- Persist each run: input, plan, tool calls (args + results), outputs, cost,
  status. Needed for debugging, audit, support and evals.
- Conversation memory scoped to user + tenant; summarise long histories;
  retention rules apply.

## Evaluate
- Scenario suite: tasks with expected end state (DB rows, messages queued),
  graded by checking state, not wording. Include adversarial cases (injection,
  ambiguous names, permission-denied tools). Track success rate, steps, cost.
