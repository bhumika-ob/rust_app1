#!/usr/bin/env bash
# Starts the project's app for agents to test: runs setup steps, launches the dev
# server in the background, waits until it responds. Config: .forge/dev.json
# Usage: app-up.sh [--no-setup]    Prints the app URL on success.
set -u
root="${CLAUDE_PROJECT_DIR:-$PWD}"; cd "$root" || exit 1
cfg=.forge/dev.json
[ -f "$cfg" ] || { echo "No $cfg. Run /forge-init (it drafts one) or create it — see .claude/forge/templates/dev.json" >&2; exit 1; }
mkdir -p .forge/run .forge/logs
get() { python3 -c 'import json,sys;d=json.load(open(sys.argv[1]));v=d.get(sys.argv[2],"");print("\n".join(v) if isinstance(v,list) else v)' "$cfg" "$1"; }
url=$(get url); health=$(get health); start=$(get start); timeout_s=$(get timeoutSeconds); timeout_s=${timeout_s:-120}
check() { code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 "${url}${health}" 2>/dev/null); [ "${code:-000}" -ge 200 ] && [ "${code:-000}" -lt 500 ]; }

# export env from config
eval "$(python3 -c 'import json,shlex,sys;d=json.load(open(sys.argv[1]));[print("export %s=%s"%(k,shlex.quote(str(v)))) for k,v in d.get("env",{}).items()]' "$cfg")"

if [ -f .forge/run/app.pid ] && kill -0 "$(cat .forge/run/app.pid)" 2>/dev/null && check; then
  echo "App already running: $url"; exit 0
fi
if [ "${1:-}" != "--no-setup" ]; then
  while IFS= read -r step; do
    [ -z "$step" ] && continue
    echo "setup: $step"
    if ! bash -c "$step" >>.forge/logs/setup.log 2>&1; then
      echo "Setup step failed: $step (see .forge/logs/setup.log)" >&2; tail -n 20 .forge/logs/setup.log >&2; exit 1
    fi
  done < <(get setup)
fi
[ -n "$start" ] || { echo "No 'start' command in $cfg" >&2; exit 1; }
echo "start: $start"
if command -v setsid >/dev/null; then setsid bash -c "$start" >.forge/logs/app.log 2>&1 < /dev/null & else nohup bash -c "$start" >.forge/logs/app.log 2>&1 < /dev/null & fi
echo $! > .forge/run/app.pid
for i in $(seq 1 "$timeout_s"); do
  if check; then echo "App is up: ${url}"; exit 0; fi
  kill -0 "$(cat .forge/run/app.pid)" 2>/dev/null || { echo "App process exited. Last log lines:" >&2; tail -n 30 .forge/logs/app.log >&2; exit 1; }
  sleep 1
done
echo "App did not respond at ${url}${health} within ${timeout_s}s. Last log lines:" >&2; tail -n 30 .forge/logs/app.log >&2; exit 1
