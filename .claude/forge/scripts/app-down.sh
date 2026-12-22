#!/usr/bin/env bash
# Stops the app started by app-up.sh (whole process group), plus optional teardown steps.
set -u
root="${CLAUDE_PROJECT_DIR:-$PWD}"; cd "$root" || exit 0
if [ -f .forge/run/app.pid ]; then
  pid=$(cat .forge/run/app.pid)
  kill -TERM -- "-$pid" 2>/dev/null || kill -TERM "$pid" 2>/dev/null
  sleep 2; kill -KILL -- "-$pid" 2>/dev/null || true
  rm -f .forge/run/app.pid; echo "App stopped."
else echo "App not running (no .forge/run/app.pid)."; fi
if [ -f .forge/dev.json ]; then
  python3 -c 'import json,sys;d=json.load(open(sys.argv[1]));[print(s) for s in d.get("teardown",[])]' .forge/dev.json | while IFS= read -r step; do
    [ -n "$step" ] && { echo "teardown: $step"; bash -c "$step" >/dev/null 2>&1 || true; }
  done
fi
exit 0
