#!/usr/bin/env bash
# Stop: while a saas-forge build is active and the last quality gate failed,
# don't let Claude end its turn claiming completion. Blocks at most twice per
# gate result so a human can always regain control.
set -u
. "$(dirname "$0")/lib.sh"
input=$(cat)
root="${CLAUDE_PROJECT_DIR:-$PWD}"
cd "$root" 2>/dev/null || exit 0
[ -f .forge/active.json ] || exit 0
[ "$(json_get "$input" "stop_hook_active")" = "true" ] && exit 0
[ "$(cat .forge/gate-logs/last-result 2>/dev/null)" = "FAIL" ] || exit 0

counter=.forge/gate-logs/stop-blocks
n=$(cat "$counter" 2>/dev/null || echo 0)
[ "$n" -ge 2 ] && exit 0
echo $((n+1)) > "$counter"

reason="saas-forge: a build is active (.forge/active.json) and the last quality gate FAILED (.forge/gate-logs/). Do not finish yet: fix the failures and re-run quality-gate.sh. If you are blocked or need the user's decision, say so clearly to the user and stop; if the build was abandoned, delete .forge/active.json."
if command -v jq >/dev/null 2>&1; then
  jq -n --arg r "$reason" '{decision:"block", reason:$r}'
else
  python3 -c 'import json,sys;print(json.dumps({"decision":"block","reason":sys.argv[1]}))' "$reason"
fi
exit 0
