---
name: forge-quick
description: Quick track for small, well-understood changes (copy, a field, a validation rule, a small UI tweak, config) - clarify, test-first change, quality gate and independent review, without the full feature pipeline.
argument-hint: "<small change>"
---

# saas-forge: quick change

Change: $ARGUMENTS

1. **Understand.** Find the relevant code (Grep/Glob/Read). Match existing
   conventions. If anything that changes the outcome is unclear, ask the
   user now (as many questions as needed, in one or more AskUserQuestion
   rounds, recommended option first).
2. **Escalate if needed.** If it touches data model, authorization, tenant
   data, money, external providers or the public API, or grows beyond ~5
   files, stop and switch to the Feature track (`forge-build` skill).
3. **Branch:** `git checkout -b forge/<kebab-name>` unless already on a feature branch.
4. **Test first** — add or update a test that fails without the change.
   Delegate UI changes to `frontend-engineer`, others to `implementer`.
5. **Gate:** `bash ".claude/forge/scripts/quality-gate.sh" --fast` until green.
6. **Review:** `code-reviewer` on the diff (plus `ux-evaluator` if UI
   visibly changed). Fix blockers/majors.
7. **Commit** with a conventional message, append one line to
   `.forge/progress.md`, and report: what changed, tests, gate result.
