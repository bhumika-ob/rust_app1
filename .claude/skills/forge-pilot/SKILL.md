---
name: forge-pilot
description: Pilot run of saas-forge on this project - self-test, start the app, build one small real feature end to end with sensible defaults, and report a checklist of what worked and what needs fixing. Use once after installing, or after changing saas-forge files.
argument-hint: "[small feature to build, optional]"
---

# saas-forge: pilot run

Goal: prove the whole team works on THIS project before real work.
Feature: $ARGUMENTS (if empty, propose 2–3 tiny, low-risk, user-visible
features that fit the codebase — e.g. "add an optional notes field to guests"
— ask the user to pick one, recommended first).

1. **Self-test:** `bash .claude/forge/scripts/selftest.sh`. Fix anything
   failing that is under `.claude/` or `.forge/`; report the rest.
2. **Init check:** if `.forge/` or `.forge/dev.json` is missing, run the
   `forge-init` steps first.
3. **App start:** `bash .claude/forge/scripts/app-up.sh`. If it fails, fix
   `.forge/dev.json` with the user (wrong command, port, missing service) until
   the app responds, then `app-down.sh`.
4. **Build the feature** with the `forge-build` skill on a branch
   `forge/pilot-<name>`. Ask the clarify questions as usual (the user may say
   "decide the rest"). Run every phase, including reviews and ship-check.
5. **Pilot report** — write `.forge/reports/pilot.md` and show the user a
   checklist, each line ✅ / ⚠️ / ❌ with one line of evidence:
   - routing picked the right track
   - research ran (web search available?) and produced sources
   - clarify questions were useful, not excessive
   - spec, design, UI prototype produced
   - each slice committed with green gates (which gates actually ran?)
   - app started for QA/UX/product evaluation; screenshots inspected
   - reviews found real issues; fix loop converged
   - hooks fired (formatting, guards, stop guard, activity log entries)
   - handoff report complete; time taken and number of agent calls
     (count lines in `.forge/activity.log` for this run)
   For every ⚠️/❌: the cause and the exact fix (a CLAUDE.md rule, a dev.json
   change, a missing project script, or a saas-forge file to adjust).
6. Leave the pilot branch for the user to merge or delete.
