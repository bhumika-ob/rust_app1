#!/usr/bin/env bash
# Shared helpers for saas-forge hook scripts.

# json_get <json> <dotted.path> — prints value or empty string. Uses jq, falls back to python3.
json_get() {
  local json="$1" path="$2"
  if command -v jq >/dev/null 2>&1; then
    printf '%s' "$json" | jq -r ".${path} // empty" 2>/dev/null
  elif command -v python3 >/dev/null 2>&1; then
    printf '%s' "$json" | python3 -c '
import json, sys
try:
    d = json.load(sys.stdin)
    for k in sys.argv[1].split("."):
        d = d.get(k) if isinstance(d, dict) else None
    print("" if d is None else d)
except Exception:
    pass
' "$path"
  fi
}

project_dir() { printf '%s' "${CLAUDE_PROJECT_DIR:-$PWD}"; }
