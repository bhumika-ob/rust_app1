# Research: how production coding agents are built (Dec 2026)

This is the research that shaped saas-forge. Every design choice in saas-forge
traces back to one of the findings below.

## 1. Anthropic — "Building effective agents"

- The best production agents use **simple, composable patterns**, not heavy
  frameworks. Start with the simplest thing; add complexity only when it pays.
- Building block = an LLM augmented with **tools, retrieval and memory**.
- Distinguishes **workflows** (predefined paths) from **agents** (model decides
  the path). Useful patterns: prompt chaining, routing, parallelization,
  orchestrator–workers, evaluator–optimizer.
- Evaluator–optimizer works best when there are **clear evaluation criteria**.

**In saas-forge:** the `/build` skill is an orchestrator-workers workflow with
fixed phases (predictable), and each worker is an agent (flexible). The
review → fix loop is evaluator-optimizer with explicit acceptance criteria.

## 2. Anthropic — "Effective harnesses for long-running agents" (Nov 2025)

- Each new session starts with **no memory**. Fix: an **initializer** run that
  creates a progress log, a structured **feature list (JSON, not Markdown —
  models rewrite Markdown)**, an init script and a first git commit.
- Every later session: read progress + git log, pick ONE feature, finish it,
  verify it end-to-end, commit, update the log.

**In saas-forge:** `/forge-init` creates `.forge/` (progress.md,
features.json, decisions/). `/forge-resume` continues from it. A
SessionStart hook injects the progress tail into every new session.

## 3. Anthropic — "Harness design for long-running application development"

- Three roles: **Planner** (prompt → product spec), **Generator** (builds),
  **Evaluator** (uses Playwright to click through the running app, grades
  against criteria, files concrete bugs).
- **Sprint contracts**: before building, generator and evaluator agree on what
  "done" means and how it will be verified. Communication via files.
- Key lesson: **separate generation from evaluation**. A standalone evaluator
  can be tuned to be skeptical; a generator rarely critiques its own work well.
- Hard thresholds per criterion — failing any one fails the sprint.
- Solo run: cheap and broken. Full harness: expensive and working.

**In saas-forge:** product-architect = planner, implementer = generator,
code-reviewer + security-auditor + qa-evaluator = independent evaluators with
fresh context. `templates/sprint-contract.md` is the contract. Gates are hard.

## 4. OpenAI — "Harness engineering: Codex in an agent-first world" (Feb 2026)

- "Humans steer. Agents execute." The engineer's job becomes designing the
  environment, specifying intent and building **feedback loops**.
- One giant AGENTS.md **failed**: context is scarce and a blob can't be
  verified. Instead: a short (~100 line) AGENTS.md as a **table of contents**,
  with a structured `docs/` directory as system of record.
- Agents got their own isolated app instance, logs and metrics to verify work.

**In saas-forge:** the CLAUDE.md block written by `init` is short and points to
`.forge/` and `docs/`. Deep knowledge lives in the `forge-saas-patterns` skill's
reference files, loaded only when needed (progressive disclosure).

## 5. Claude Code extension model (official docs)

- **CLAUDE.md** = always-on context. **Skills** = reusable knowledge + invocable
  workflows (loaded on demand). **Subagents** = isolated context windows that
  return summaries. **Hooks** = deterministic automation on lifecycle events.
  **Plugins** = packaging layer that bundles all of the above.
- Subagent best practice: short descriptions, **restrict tools** to what's
  needed, use project memory.
- Plugins load straight from a folder **or a .zip** with `--plugin-dir`.

**In saas-forge:** it uses CLAUDE.md, skills, subagents and hooks directly as plain
project files in `.claude/` (no plugin packaging). Reviewers/auditors are read-only.
Hooks do the things that must happen every time (formatting, blocking
dangerous commands) so the model doesn't have to remember.

## 6. Anthropic — Rattle (released Dec 17, 2026)

- Rust-like, **dependently typed** language. Functions carry `requires` /
  `ensures` contracts proved by the AnTT proof checker, down to x86 bytes.
- Ships **two Agent Skills** so coding models can write Rattle code + proofs.
- **Research preview**: not maintained, not security audited, x86-64 Linux
  only, Bazel build, not for deployment.

**In saas-forge:** Rattle is an *optional* "verified core" track
(`forge-rattle-verify` skill + `formal-verifier` agent). It is used to **prove the
spec** of small, critical, pure logic (billing/proration math, quota counters,
permission matrices, state machines) and the proven properties become
property-based tests on the production TypeScript/Python code. Rattle code is
never shipped to production while it is a research preview.

## 7. Common traits of the strongest agents (Devin, Codex, Claude Code, Cursor)

1. Explore the codebase before writing (match existing conventions).
2. Plan → spec → acceptance criteria before code.
3. Run real feedback loops: tests, type checks, linters, the running app.
4. Independent verification, not self-grading.
5. Externalized memory (files + git), small commits, resumable.
6. Guardrails: sandboxing, permission prompts, command blocklists.
7. Ask humans only for genuine decisions; otherwise state assumptions and go.

## Sources

- https://www.anthropic.com/engineering/building-effective-agents
- https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents
- https://www.anthropic.com/engineering/harness-design-long-running-apps
- https://openai.com/index/harness-engineering/
- https://code.claude.com/docs/en/features-overview
- https://code.claude.com/docs/en/sub-agents
- https://code.claude.com/docs/en/skills
- https://code.claude.com/docs/en/plugins/create
- https://github.com/anthropics/rattle
