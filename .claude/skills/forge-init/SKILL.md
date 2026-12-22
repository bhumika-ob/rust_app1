---
name: forge-init
description: Bootstrap saas-forge in the current project. Creates the .forge/ memory folder (progress log, features.json, specs, designs, decisions), detects the stack, and adds a short saas-forge section to CLAUDE.md. Run once per project.
---

# saas-forge: init

Set the project up so any session (today or in a month) can pick up work.

1. Run `bash ".claude/forge/scripts/detect-stack.sh"` and show the result.
2. Create the memory folder:

   ```
   .forge/
     progress.md        # append-only log: date, feature, what changed, next step
     features.json      # [{ "id": "AC-1", "feature": "...", "status": "todo|doing|done", "tests": [] }]
     lessons.md         # durable lessons from retros
     briefs/  research/  specs/  designs/  contracts/  decisions/  reports/
   ```

   Seed `progress.md` with a header and today's date. Seed `features.json` with `[]`.
3. If the repo has no git history, run `git init` and make an initial commit.
4. Add this block to the project's `CLAUDE.md` (create the file if missing;
   keep the whole file short — it is a table of contents, not an encyclopedia):

   ```markdown
   ## saas-forge — AI engineering team (always use it)
   - For ANY request to build, add, change, fix, refactor, upgrade, review or
     ship code in this repo, use the `forge-team` skill first. It picks
     the track (feature / quick / fix / refactor / upgrade / perf / review /
     audit / research / spec / pr) and runs the specialist agents.
   - Never skip the track's quality gate or independent review. Never report
     work as done with failing gates.
   - Memory: `.forge/progress.md`, `.forge/features.json`, `.forge/lessons.md`;
     specs `.forge/specs/`, designs `.forge/designs/`, ADRs `.forge/decisions/`
   - Stack & commands: <paste detect-stack summary: lint / typecheck / test / e2e / dev>
   - House rules: tests first; every AC has a test; tenant_id on tenant data;
     no secrets in code; match existing conventions
   - Lessons (from retros): <one-line bullets added over time>
   ```
5. Ask the user (as many AskUserQuestion rounds as needed) which defaults to record in
   `.forge/decisions/0000-defaults.md`: tenancy model (shared DB + tenant_id /
   schema-per-tenant / DB-per-tenant), auth provider, billing provider.
   If the user is not around, pick shared DB + tenant_id with row-level
   security and the auth already in the repo; record that.
   Always record `rattle: auto` (do not ask): verified-core logic is proved
   with Rattle automatically when the machine supports it, otherwise covered by
   invariant property tests. The user can change it to `rattle: off` later.
5a. **Dev environment** — draft `.forge/dev.json` from
   `.claude/forge/templates/dev.json` using what detect-stack and the repo show
   (docker compose services, install command, migrate + seed commands, dev
   script, port: Next/Rails 3000, Vite 5173, Django/FastAPI 8000, or what the
   config says). For monorepos, start the app(s) the features touch.
   Verify it: `bash .claude/forge/scripts/app-up.sh` then `app-down.sh`. Fix
   until the app responds; ask the user only for things you can't find (e.g.
   a missing secret name). Never put secret values in dev.json — only names
   already in the local `.env`.
5b. **Team-safe memory** — append to `.gitattributes`:
   `.forge/progress.md merge=union` and `.forge/lessons.md merge=union`
   (parallel developers' log lines merge instead of conflicting), and to
   `.gitignore`: `.forge/logs/`, `.forge/run/`, `.forge/gate-logs/`,
   `.forge/activity.log`, `.forge/ux/`, `.forge/qa/*.png` (per-machine output).
   Keep `features.json` entries keyed by feature + AC id and edit only your
   feature's entries, so concurrent features rarely conflict.
6. Run `bash ".claude/skills/forge-rattle-verify/scripts/check-env.sh"` and
   record the result in the defaults file. If supported, pre-install the
   official Rattle skills now (no prompt):
   `bash ".claude/skills/forge-rattle-verify/scripts/install-rattle-skills.sh" --if-missing`.
8. Run `bash .claude/forge/scripts/selftest.sh` and show the result.
9. Suggest adding `.forge/` to git (it is project memory, not cache).
