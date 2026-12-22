---
name: forge-audit
description: Whole-codebase health audit - architecture, security, tenant isolation, test coverage, performance, dependencies, UX/accessibility and docs - producing a prioritised improvement plan. Use when onboarding a repo, before a big release, or periodically.
argument-hint: "[area to focus on, optional]"
---

# saas-forge: codebase audit

Focus: $ARGUMENTS (empty = everything)

All agents are read-only for this skill except for writing reports in `.forge/audit/`.

1. `system-architect` → Codebase Brief + architecture risks.
2. In parallel:
   - `security-auditor` — whole-repo pass (authz on every route, tenant
     scoping, secrets, dependency CVEs, injection, SSRF, uploads).
   - `database-engineer` — schema/index/constraint/RLS review and slow-query candidates.
   - `test-engineer` — coverage map; untested critical paths (auth, billing, tenant isolation).
   - `performance-engineer` — quick measurements of key pages/endpoints if runnable.
   - `ux-evaluator` — key journeys and accessibility (app started via `app-up.sh`).
3. Run `bash ".claude/forge/scripts/quality-gate.sh"` to record the baseline.
4. Write `.forge/audit/<date>.md`: scorecard per area (A–F), top 10 risks
   with evidence, and a prioritised plan (quick wins / next sprint /
   strategic), each item sized S/M/L and mapped to a saas-forge track.
5. Report the scorecard and top 5 actions to the user; offer to start the
   first one.
