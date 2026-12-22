---
name: forge-retro
description: Retrospective after a feature or fix - records what went well, what went wrong and durable lessons into .forge/lessons.md, agent memory and the project's CLAUDE.md so the team gets better on this codebase over time.
---

# saas-forge: retrospective

1. Read the feature's spec, design, progress log, review/QA/UX reports and
   the fix-loop history (which findings came up, how many rounds).
2. Identify:
   - recurring review findings (e.g. "missing tenant filter in raw query")
   - wrong assumptions that the user corrected
   - slow or flaky tests, gate gaps
   - conventions discovered in this codebase
3. Append to `.forge/lessons.md` (date, feature, lesson, action).
4. Turn durable lessons into rules:
   - project conventions → a one-line bullet in the saas-forge section of
     the project's `CLAUDE.md` (keep that section under ~30 lines; link to
     `.forge/lessons.md` for detail)
   - mechanical checks → suggest a lint rule, test, or a pattern in
     `scripts/quality-gate.sh` (tell the user; don't edit the saas-forge files unasked)
5. Report 3–5 bullets: what will be done differently next time.
