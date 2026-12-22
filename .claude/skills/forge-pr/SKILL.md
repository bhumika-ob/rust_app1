---
name: forge-pr
description: Prepare a pull request for the current branch - final gate run, PR title and description from the spec, ACs, tests, screenshots, migrations and rollout notes. Opens the PR with gh only when the user explicitly asks.
argument-hint: "[base branch, default main]"
---

# saas-forge: pull request

Base branch: $ARGUMENTS (empty = `main`, falling back to `master`).

1. Run `bash ".claude/forge/scripts/quality-gate.sh"`. If anything
   fails, stop and report; do not prepare a PR on red.
2. Gather: commits (`git log <base>..HEAD --oneline`), the spec, the handoff
   report, review/QA/UX reports, screenshots in `.forge/ux/`.
3. Check for a PR template (`.github/pull_request_template.md` or
   `.github/PULL_REQUEST_TEMPLATE/`) and follow it.
4. `tech-writer` drafts `.forge/reports/<feature>-pr.md`:
   - title in conventional-commit style
   - summary (2–4 sentences), linked issue if known
   - AC → test table
   - screenshots (mobile + desktop) for UI changes
   - migrations and rollout/rollback, new env vars (names only)
   - risks and what reviewers should focus on
5. Show the user the title and description.
6. **Only if the user explicitly asks** to push/open it: `git push -u origin
   <branch>` and `gh pr create --base <base> --title ... --body-file ...`.
   Never push to main/master, never force-push, never merge.
