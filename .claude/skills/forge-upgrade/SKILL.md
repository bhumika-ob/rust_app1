---
name: forge-upgrade
description: Dependency and framework upgrade track - research changelogs, breaking changes and CVEs, upgrade in small batches with the quality gate after each, fix breakages, review. Use to update packages, frameworks, runtimes or fix vulnerable dependencies.
argument-hint: "[package(s) or 'all' or 'security']"
---

# saas-forge: upgrade dependencies

Scope: $ARGUMENTS (empty = outdated + vulnerable packages)

1. **Inventory:** list outdated and vulnerable packages with the package
   manager (`npm outdated`, `pnpm outdated`, `npm audit`, `pip list --outdated`,
   `pip-audit`, `go list -u -m all`, `cargo outdated`) — read-only.
2. **Research:** `tech-researcher` reads the official changelogs/migration
   guides for each major upgrade: breaking changes, required code changes,
   peer dependency constraints, CVEs fixed. Writes `.forge/research/upgrade-<date>.md`.
3. **Plan batches:** security fixes first; then patch/minor in groups; each
   major separately. Show the plan to the user and confirm majors.
4. **Branch:** `git checkout -b chore/upgrade-<date>`.
5. **Per batch:** upgrade with the package manager (never hand-edit
   lockfiles) → apply migration-guide changes (`implementer`) → full
   quality gate → commit. If a batch can't go green, revert it and report.
6. **Review:** `code-reviewer` on code changes; `security-auditor` confirms
   vulnerabilities are resolved.
7. Report: upgraded versions, code changes, what was deferred and why.
