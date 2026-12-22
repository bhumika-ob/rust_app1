---
name: forge-research
description: Market and technology research for a feature or product idea - competitors, feature matrix, UX patterns, pricing, user pain points, and current best libraries/services for your stack. Use before planning a new feature, or on its own to explore an idea.
argument-hint: "<feature or product idea>"
---

# saas-forge: research

Topic: $ARGUMENTS

1. Run `bash ".claude/forge/scripts/detect-stack.sh"` (skip if not in a code project).
2. Launch in parallel:
   - `market-researcher` → `.forge/research/<topic>-market.md`
   - `tech-researcher` → `.forge/research/<topic>-tech.md`
   (create `.forge/research/` if missing)
3. Return a digest to the user:
   - top competitors and how they do it (one line each)
   - table stakes vs differentiators
   - pricing / plan-limit norms
   - recommended tech additions with one-line reasons
   - the scope questions the user should decide
4. Offer next steps: `/forge-spec <topic>` or `/forge-build <topic>`.
