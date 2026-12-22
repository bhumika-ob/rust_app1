---
name: forge-spec
description: Turn a rough requirement into a precise product + technical spec with numbered testable acceptance criteria, without writing code. Use when the user wants to plan or estimate before building.
argument-hint: "<requirement>"
---

# saas-forge: spec only

Requirement: $ARGUMENTS

1. In parallel: `system-architect` produces a short Codebase Brief
   (read-only), `market-researcher` writes the market research and
   `tech-researcher` writes the tech research (see Phase 1 of the build
   skill, including when to skip). Show the user a short research digest.
2. Have `product-architect` (with the brief and research) write `.forge/specs/<feature>.md` using
   `.claude/forge/templates/spec.md`.
3. Clarify with the user exactly as in Phase 2a of the build skill
   (`.claude/skills/forge-build/SKILL.md`): go through the readiness
   checklist, ask every necessary question in topic rounds (no limit),
   ask follow-ups, then get the spec approved.
4. Have `system-architect` write `.forge/designs/<feature>.md` (data model, API
   contract, authz matrix, slice plan, risks).
5. Return to the user: the AC list, key design decisions, open questions,
   a slice plan with relative sizes (S/M/L), and the command to build it:
   `/forge-build .forge/specs/<feature>.md`.
