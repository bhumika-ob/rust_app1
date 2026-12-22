---
name: forge-review
description: Independent, skeptical review of the current branch or uncommitted changes by fresh-context code-reviewer, security-auditor and qa-evaluator agents. Use before merging any change, including human-written code.
argument-hint: "[base branch, default main]"
---

# saas-forge: review

Base branch: $ARGUMENTS (if empty, use `main`, falling back to `master`).

1. Collect the diff: `git diff <base>...HEAD` plus `git diff` for uncommitted
   work. List changed files. Find any spec in `.forge/specs/` that matches.
2. Run `bash ".claude/forge/scripts/quality-gate.sh"` and keep the output.
3. If dynamic workflows are available, prefer `/forge-review-verify`
   with args `{ "base": "<base>", "ui": <bool>, "db": <bool> }`
   (reviewers + adversarial verification of each serious finding), then
   continue at step 4 with its confirmed findings. Otherwise launch in parallel, giving each only the diff, file list, spec (if any) and
   gate output — never your own opinion of the code:
   - `code-reviewer`
   - `security-auditor`
   - `qa-evaluator` (only if there is a spec or runnable tests)
   - `ux-evaluator` (only if UI files changed: components, pages, styles)
   - `database-engineer` (only if migrations, schema or heavy queries changed)
   - `performance-engineer` (only if hot paths, public pages or bulk jobs changed)
4. Merge and de-duplicate findings. Output one table sorted by severity:
   `severity | file:line | finding | why it matters | suggested fix`.
5. End with a verdict: **APPROVE**, **APPROVE WITH NITS**, or **CHANGES REQUIRED**.
   Offer to fix blockers/majors with the `implementer`; do not change code
   unless the user says yes.
