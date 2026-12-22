---
name: forge-resume
description: Resume unfinished saas-forge work from .forge/progress.md, features.json and git history, then continue the build pipeline from the right phase.
---

# saas-forge: resume

1. Read the last 60 lines of `.forge/progress.md`, all of `.forge/features.json`,
   `git log --oneline -15`, `git status`, and the newest files in
   `.forge/specs/`, `.forge/designs/`, `.forge/contracts/`.
2. Run the quality gate (`bash ".claude/forge/scripts/quality-gate.sh"`)
   to learn the true current state. Do not trust the log over the tests.
3. Tell the user in ≤ 5 lines: feature, phase reached, ACs done/remaining,
   gate status, next step.
4. Continue the `forge-build` skill (`.claude/skills/forge-build/SKILL.md`)
   from that phase. Pick the next `todo`/`doing` AC; finish one slice fully
   (tests green, committed, logged) before starting another.
