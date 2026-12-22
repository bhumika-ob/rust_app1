---
name: forge-train
description: Train a machine learning model for a product feature on the user's own machine only (classic ML or small local LoRA fine-tunes) - baseline first, data prep, training, evaluation, model card, packaging and serving. Never uses paid training. Use when the user asks to train, fine-tune or build a predictive or ML model.
argument-hint: "<what the model should predict or do>"
---

# saas-forge: train a model (free, local compute only)

Goal: $ARGUMENTS

1. **Clarify** with the user (AskUserQuestion rounds, as many as needed): what
   decision the model supports, the target/label, available data and its
   size, how predictions appear in the product, acceptable error, privacy
   limits. Skip questions the code or data already answer.
2. **Hardware:** `bash ".claude/forge/scripts/ml-hardware.sh"`. If the
   goal needs more than this machine can do, say so and propose the best
   free alternative (smaller model, classic ML, prompting, RAG). **Never**
   propose or start paid training.
3. **Branch:** `git checkout -b ml/<kebab-name>`.
4. Delegate to `ml-engineer`: baseline → data → train → evaluate → model card
   → package → tests (see its instructions and
   `.claude/skills/forge-saas-patterns/references/ml-training.md`).
5. **Decide:** ship only if the model beats the baseline on the test set
   by a meaningful margin and per-segment results are acceptable. Otherwise
   report honestly and keep the baseline.
6. **Integrate** the model into the product through the normal build
   pipeline (implementer/frontend-engineer slices, feature flag, analytics),
   then independent review: `code-reviewer`, `security-auditor` (data
   privacy, PII in features/logs), `qa-evaluator`, and `product-evaluator` if
   users see the predictions.
7. Commit, log to `.forge/progress.md`, and report: metrics vs baseline,
   per-segment results, artifact size, latency, model card path, retraining plan.
