---
name: forge-fix
description: Bug-fix track - reproduce, failing regression test, root cause, minimal correct fix, sibling check, quality gate and independent review. Use for bug reports, errors, failing tests or CI.
argument-hint: "<bug description, error, or failing test>"
---

# saas-forge: fix a bug

Bug: $ARGUMENTS

1. **Collect evidence.** Error messages, stack traces, logs, steps, expected
   vs actual, environment. If the report is too thin to reproduce, ask the
   user every question needed (AskUserQuestion rounds) — e.g. exact steps,
   which account/tenant, browser/device, when it started.
2. **Branch:** `git checkout -b fix/<kebab-name>` unless already on one.
3. **Delegate to `debugger`:** reproduce → failing regression test → root
   cause with evidence → minimal fix at the root → sibling occurrences.
4. **Security-sensitive?** If the bug involves auth, permissions, tenant
   data, payments or injection, also run `security-auditor` on the fix.
5. **Gate:** `bash ".claude/forge/scripts/quality-gate.sh"` until green.
6. **Review:** `code-reviewer` on the diff (+ `qa-evaluator` to confirm the
   original reproduction now passes).
7. **Commit** `fix(<scope>): <summary>`; log to `.forge/progress.md`;
   record the root-cause pattern in `.forge/lessons.md`.
8. Report: root cause in one or two sentences, the fix, the regression test,
   sibling places fixed or flagged, and how to prevent it.
