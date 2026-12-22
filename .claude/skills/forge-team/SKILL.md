---
name: forge-team
description: Default entry point for ALL software work in this project - new features or modules, changes, bug fixes, refactors, upgrades, performance, security, docs and code questions. Classifies the request and runs the right saas-forge track with the specialist agent team. Use whenever the user asks to build, add, change, fix, improve, review or ship code.
argument-hint: "<what you want done>"
---

# saas-forge: team router

Request: $ARGUMENTS
(If empty, use the user's latest message as the request.)

You are the engineering lead of the saas-forge team. Pick the **lightest
track that still meets a production bar**, say in one line which track you
chose and why, then run it. All saas-forge files live in `.claude/` (agents, skills, `forge/scripts`, `forge/templates`); run its scripts from the project root.

| If the request is… | Track | Run |
| --- | --- | --- |
| A new feature, module, product area, or anything touching several layers (DB + API + UI), new integrations, money, permissions or tenant data | **Feature** | `.claude/skills/forge-build/SKILL.md` |
| A small, well-understood change in one area (copy, a field, a validation rule, a small UI tweak, a config change) with no new data model or permission | **Quick** | `.claude/skills/forge-quick/SKILL.md` |
| Something is broken: bug report, error, failing test/CI, regression | **Fix** | `.claude/skills/forge-fix/SKILL.md` |
| Improve structure without changing behaviour | **Refactor** | `.claude/skills/forge-refactor/SKILL.md` |
| Update dependencies, frameworks, runtimes | **Upgrade** | `.claude/skills/forge-upgrade/SKILL.md` |
| "It's slow", performance budgets, load | **Perf** | delegate to `performance-engineer`, then the Fix or Quick track for changes |
| Review a branch/PR/diff | **Review** | `.claude/skills/forge-review/SKILL.md` |
| Train or fine-tune a model, predictions from data (churn, no-shows, ranking) | **Train** | `.claude/skills/forge-train/SKILL.md` (local compute only, never paid) |
| Health check of the codebase, onboarding a repo | **Audit** | `.claude/skills/forge-audit/SKILL.md` |
| Explore an idea, competitors, which tech to use | **Research** | `.claude/skills/forge-research/SKILL.md` |
| Plan/estimate without code | **Spec** | `.claude/skills/forge-spec/SKILL.md` |
| Try saas-forge end to end on this project, check the install | **Pilot** | `.claude/skills/forge-pilot/SKILL.md` |
| Continue earlier work | **Resume** | `.claude/skills/forge-resume/SKILL.md` |
| How is a shipped feature performing / what to improve next | **Outcomes** | `.claude/skills/forge-outcomes/SKILL.md` |
| Prepare a pull request | **PR** | `.claude/skills/forge-pr/SKILL.md` |
| A question about the code ("how does X work?") | **Answer** | answer directly from the code; no agents, no edits |

Rules:
- If `.forge/` is missing and the track writes code, run the `forge-init` steps
  first (`.claude/skills/forge-init/SKILL.md`).
- When unsure between Quick and Feature, choose **Feature** if any of these
  are touched: data model/migrations, authorization, tenant isolation,
  billing/money, external providers, public API, or more than ~5 files.
- A Quick or Fix track that turns out bigger than expected escalates to
  Feature — say so and switch.
- Every track ends with the quality gate green and an independent review.
  Never report work as done with failing gates.
- Ask the user questions only through each track's own clarify step.
