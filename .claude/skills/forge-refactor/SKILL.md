---
name: forge-refactor
description: Safe refactoring track - characterization tests first, small behaviour-preserving steps with green tests after each, independent review. Use to restructure, clean up, split modules, remove duplication or pay down tech debt.
argument-hint: "<what to refactor and why>"
---

# saas-forge: refactor

Target: $ARGUMENTS

1. **Define the goal** (readability, modularity, performance, removing
   duplication) and what must NOT change (public API, behaviour, DB schema).
   Ask the user if scope or constraints are unclear.
2. **Branch:** `git checkout -b refactor/<kebab-name>`.
3. **Safety net:** `test-engineer` adds characterization tests around the
   current behaviour (including odd edge cases) until coverage of the
   target is high. Run them green before touching code.
4. **Plan small steps** (extract, rename, move, inline, introduce
   interface…). `implementer` performs them one at a time; run tests after
   each step and commit each green step.
5. **No behaviour change.** Any intentional behaviour change becomes a
   separate Quick or Feature task.
6. **Gate + review:** full quality gate; `code-reviewer` checks the diff for
   accidental behaviour changes and real improvement.
7. Report: before/after structure, metrics if relevant (file size, duplication,
   complexity), commits, follow-ups.
