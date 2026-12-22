#!/usr/bin/env bash
# SessionStart: activate the saas-forge team for this project and show current state.
set -u
root="${CLAUDE_PROJECT_DIR:-$PWD}"
cd "$root" 2>/dev/null || exit 0

cat <<'TXT'
## saas-forge engineering team is active in this project
For any request to build, add, change, fix, refactor, upgrade, speed up, secure,
review or ship code, first invoke the `forge-team` skill. It chooses the
track (feature / quick / fix / refactor / upgrade / perf / review / audit /
research / spec / pr) and runs the specialist agents with quality gates and
independent review. Plain questions about the code can be answered directly.
TXT

[ -d .forge ] || { echo "(.forge/ not initialised yet — the team skill will run init on first coding task.)"; exit 0; }

echo
echo "### Current saas-forge state"
if [ -f .forge/active.json ]; then echo "Active build: $(cat .forge/active.json)"; fi
if [ -f .forge/features.json ] && command -v jq >/dev/null 2>&1; then
  jq -r 'if type=="array" and length>0 then
    "Acceptance criteria: " + ([.[]|select(.status=="done")]|length|tostring) + " done / " + (length|tostring) + " total; in progress: " + ([.[]|select(.status=="doing")|.id]|join(", "))
    else empty end' .forge/features.json 2>/dev/null
fi
[ -f .forge/gate-logs/last-result ] && echo "Last quality gate: $(cat .forge/gate-logs/last-result)"
if [ -f .forge/progress.md ]; then echo "Recent progress:"; tail -n 15 .forge/progress.md; fi
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "Git: branch $(git branch --show-current 2>/dev/null), $(git status --porcelain 2>/dev/null | wc -l | tr -d ' ') uncommitted file(s)"
  git log --oneline -3 2>/dev/null
fi
[ -f .forge/active.json ] && echo "To continue the active build, use the forge-resume skill."
exit 0
