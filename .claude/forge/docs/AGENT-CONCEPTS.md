# Agent concepts covered by saas-forge

| Concept | Where |
| --- | --- |
| Augmented LLM: tools, retrieval, memory | Claude Code tools; WebSearch/WebFetch in researchers; `.forge/` + agent `memory: project` |
| Routing | `.claude/skills/forge-team` picks a track per request |
| Prompt chaining | `.claude/skills/forge-build` phases 0–8, each output feeds the next |
| Orchestrator–workers | lead session delegates to 21 specialist subagents |
| Parallelization (sectioning) | research ×3, reviewers ×4, worktree-isolated parallel slices |
| Parallelization (voting / adversarial) | `.claude/workflows/forge-review-verify.js`: verifiers try to disprove findings |
| Evaluator–optimizer | independent reviewers + fix loop with hard thresholds |
| Planning | spec → design → sprint contract before code |
| Reflection / self-check | agents screenshot and inspect their own UI; quality gate after each slice |
| Human in the loop | clarify rounds, spec approval, UI prototype approval, merge |
| Long-running work, checkpoints | small commits, progress log, features.json, `resume`, session-start context |
| Context engineering | short CLAUDE.md block, progressive disclosure via skill references, isolated subagent contexts, file handoffs |
| Guardrails | PreToolUse hooks (commands, files, secrets), read-only reviewers, never deploy/push |
| Deterministic enforcement | hooks (format, block, Stop-on-red-gate) instead of relying on prompts |
| Tool specialisation / least privilege | per-agent `tools` lists |
| Structured outputs | JSON schemas in workflow agents; spec/contract templates |
| Observability | `.forge/activity.log` (every agent/skill call), gate logs, QA/UX/perf reports |
| Learning over time | `retro` → `.forge/lessons.md`, agent memory, CLAUDE.md lessons |
| Research grounding | market + tech research with sources and dates |
| Formal verification | optional Rattle track for critical pure logic |
| External tools (MCP) | optional Playwright/GitHub connections (docs/OPTIONAL-CONNECTIONS.md) |
| Outcome evaluation | `product-evaluator` (persona JTBD sessions, competitive bar, outcome rubric) and `outcomes` (real usage vs targets → iteration) |
| AI features in your product | `ai-engineer` + references ai-rag.md (RAG), ai-agents.md (tool calling), ai-ops.md (tracing, cost, quality, safety) |
| Model training (free) | `ml-engineer` + `forge-train` track + ml-training.md; local CPU/GPU only, paid training blocked by a hook |
