#!/usr/bin/env bash
# saas-forge self-test.
#   selftest.sh          static checks (install integrity, hooks, scripts)   — free, instant
#   selftest.sh --live   also asks Claude Code 4 routing questions in plan mode (no edits;
#                        uses a little of your Claude usage) and checks the right skill fires
set -u
root="${CLAUDE_PROJECT_DIR:-$PWD}"; cd "$root" || exit 1
pass=0; fail=0
ok(){ echo "PASS  $1"; pass=$((pass+1)); }; bad(){ echo "FAIL  $1"; fail=$((fail+1)); }

# --- static ---
n=$(grep -l "<!-- saas-forge agent -->" .claude/agents/*.md 2>/dev/null | wc -l | tr -d ' ')
[ "$n" -ge 20 ] && ok "agents installed ($n)" || bad "agents installed ($n, expected ≥ 20) — re-run install.sh"
for d in .claude/skills/forge-*/; do
  name=$(grep -m1 '^name:' "$d/SKILL.md" 2>/dev/null | awk '{print $2}')
  [ "$name" = "$(basename "$d")" ] || bad "skill name mismatch in $d"
done
s=$(ls -d .claude/skills/forge-*/ 2>/dev/null | wc -l | tr -d ' ')
[ "$s" -ge 20 ] && ok "skills installed ($s)" || bad "skills installed ($s, expected ≥ 20)"
python3 - <<'PY' && ok "hooks present in .claude/settings.json" || bad "hooks missing in .claude/settings.json — re-run install.sh"
import json,sys
s=json.load(open('.claude/settings.json')); h=json.dumps(s.get('hooks',{}))
need=['guard-bash.sh','guard-files.sh','format-file.sh','session-context.sh','stop-guard.sh','log-agent.sh']
sys.exit(0 if all(n in h for n in need) else 1)
PY
for f in .claude/forge/scripts/*.sh; do bash -n "$f" 2>/dev/null || bad "syntax error in $f"; [ -x "$f" ] || bad "not executable: $f"; done
ok "scripts parse"
printf '{"tool_input":{"command":"git push --force origin main"}}' | bash .claude/forge/scripts/guard-bash.sh >/dev/null 2>&1; [ $? -eq 2 ] && ok "guard blocks force-push to main" || bad "guard did not block force-push"
printf '{"tool_input":{"command":"npm test"}}' | bash .claude/forge/scripts/guard-bash.sh >/dev/null 2>&1; [ $? -eq 0 ] && ok "guard allows normal commands" || bad "guard blocked a normal command"
printf '{"tool_input":{"command":"curl https://api.openai.com/v1/fine_tuning/jobs"}}' | bash .claude/forge/scripts/guard-bash.sh >/dev/null 2>&1; [ $? -eq 2 ] && ok "guard blocks paid training" || bad "guard did not block paid training"
printf '{"tool_input":{"file_path":"x/.env","content":"A=1"}}' | bash .claude/forge/scripts/guard-files.sh >/dev/null 2>&1; [ $? -eq 2 ] && ok "guard protects .env" || bad "guard did not protect .env"
bash .claude/forge/scripts/session-context.sh | grep -q "forge-team" && ok "session-start routing message" || bad "session-start message missing"
command -v jq >/dev/null && ok "jq available" || echo "WARN  jq not installed (python3 fallback in use)"
[ -f .forge/dev.json ] && ok "dev environment configured (.forge/dev.json)" || echo "WARN  .forge/dev.json missing — run /forge-init so agents can start your app"
grep -q "forge-team" CLAUDE.md 2>/dev/null && ok "CLAUDE.md has the saas-forge block" || echo "WARN  CLAUDE.md block missing — run /forge-init"

# --- live routing ---
if [ "${1:-}" = "--live" ]; then
  command -v claude >/dev/null || { bad "claude CLI not found"; }
  live() { # name, prompt, regex-of-skills-expected (or NONE)
    local out; out=$(timeout 240 claude -p "$2" --permission-mode plan --max-turns 4 --output-format stream-json --verbose 2>/dev/null)
    local fired; fired=$(printf '%s' "$out" | grep -oE '"skill" *: *"[^"]+"' | sed -E 's/.*"([^"]+)"$/\1/' | sort -u | tr '\n' ' ')
    if [ "$3" = "NONE" ]; then
      printf '%s' "$fired" | grep -qE 'forge-(build|quick|fix|refactor)' && bad "$1 (fired: $fired)" || ok "$1"
    else
      printf '%s' "$fired" | grep -qE "$3" && ok "$1 (fired: ${fired:-none})" || bad "$1 (fired: ${fired:-none}; expected $3)"
    fi
  }
  live "feature request → team/build" "We need guests to RSVP with plus-ones and a meal choice on the invitation page, and hosts should see the headcount. Please build it." 'forge-(team|build)'
  live "bug report → team/fix" "The RSVP page crashes on Safari with TypeError: undefined is not an object (evaluating 'guest.mealChoice.id') when a guest has no meal choice. Fix it." 'forge-(team|fix)'
  live "small change → team/quick" "Change the RSVP button label from Submit to Count me in." 'forge-(team|quick)'
  live "plain question → no pipeline" "Quick question: what is the difference between a soft delete and a hard delete?" NONE
fi
echo; echo "Self-test: $pass passed, $fail failed"
[ $fail -eq 0 ]
