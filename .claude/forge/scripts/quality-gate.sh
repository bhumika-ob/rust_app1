#!/usr/bin/env bash
# Runs every quality gate the project supports and prints a PASS/FAIL table.
# Exit code 0 only if every gate that ran passed.
# Usage: quality-gate.sh [--fast]   (--fast skips e2e and build)
set -u
root="${CLAUDE_PROJECT_DIR:-$PWD}"
cd "$root" || exit 1
fast=0; [ "${1:-}" = "--fast" ] && fast=1
export CI=1 FORCE_COLOR=0 NODE_ENV=test

results=(); failed=0
logdir=".forge/gate-logs"; mkdir -p "$logdir"

gate() { # name, command...
  local name="$1"; shift
  local log="$logdir/${name//[^a-zA-Z0-9]/_}.log"
  if timeout 900 bash -c "$*" >"$log" 2>&1; then
    results+=("PASS  $name")
  else
    results+=("FAIL  $name   (log: $log)")
    failed=1
    echo "----- $name (last 40 lines) -----"; tail -n 40 "$log"
  fi
}

pkg_has_script() { command -v jq >/dev/null && jq -e --arg s "$1" '.scripts[$s] // empty' package.json >/dev/null 2>&1; }

mono_done=0
if [ -f turbo.json ]; then
  tasks=$(python3 -c 'import json;d=json.load(open("turbo.json"));t=d.get("tasks",d.get("pipeline",{}));print(" ".join(k for k in ["lint","typecheck","type-check","test","build"] if k in t))' 2>/dev/null)
  [ $fast -eq 1 ] && tasks=$(echo "$tasks" | sed 's/\bbuild\b//')
  [ -n "$tasks" ] && { gate "turbo: $tasks" "npx --no-install turbo run $tasks --continue"; mono_done=1; }
elif [ -f nx.json ]; then
  t="lint,typecheck,test"; [ $fast -eq 0 ] && t="$t,build"
  gate "nx affected: $t" "npx --no-install nx affected -t $t --base=\$(git merge-base HEAD main 2>/dev/null || git merge-base HEAD master 2>/dev/null || echo HEAD~1)"; mono_done=1
elif [ -f pnpm-workspace.yaml ]; then
  for s in lint typecheck test; do gate "pnpm -r $s" "pnpm -r --if-present run $s"; done
  [ $fast -eq 0 ] && gate "pnpm -r build" "pnpm -r --if-present run build"; mono_done=1
elif [ -f package.json ] && grep -q '"workspaces"' package.json; then
  if [ -f yarn.lock ] && yarn --version 2>/dev/null | grep -qv '^1\.'; then
    for s in lint typecheck test; do gate "yarn workspaces $s" "yarn workspaces foreach -A --parallel run $s"; done
  else
    for s in lint typecheck test; do gate "npm workspaces $s" "npm run $s --workspaces --if-present"; done
  fi
  mono_done=1
fi

if [ -f package.json ] && [ $mono_done -eq 0 ]; then
  if [ -f pnpm-lock.yaml ]; then r="pnpm run"; elif [ -f yarn.lock ]; then r="yarn"; elif [ -f bun.lockb ] || [ -f bun.lock ]; then r="bun run"; else r="npm run --silent"; fi
  pkg_has_script lint && gate "lint" "$r lint"
  if pkg_has_script typecheck; then gate "typecheck" "$r typecheck"
  elif pkg_has_script type-check; then gate "typecheck" "$r type-check"
  elif [ -f tsconfig.json ] && [ -x node_modules/.bin/tsc ]; then gate "typecheck" "node_modules/.bin/tsc --noEmit"; fi
  if pkg_has_script test:unit; then gate "unit tests" "$r test:unit"
  elif pkg_has_script test; then gate "tests" "$r test"; fi
  pkg_has_script test:integration && gate "integration tests" "$r test:integration"
  if [ $fast -eq 0 ]; then
    if pkg_has_script test:e2e; then gate "e2e tests" "$r test:e2e"; elif pkg_has_script e2e; then gate "e2e tests" "$r e2e"; fi
    pkg_has_script build && gate "build" "$r build"
  fi
fi

if [ -f pyproject.toml ] || [ -f requirements.txt ]; then
  py_run=""; [ -f uv.lock ] && py_run="uv run "; [ -f poetry.lock ] && py_run="poetry run "
  command -v ruff >/dev/null 2>&1 || [ -n "$py_run" ] && gate "ruff" "${py_run}ruff check ."
  grep -qs "\[tool.mypy\]" pyproject.toml mypy.ini setup.cfg && gate "mypy" "${py_run}mypy ."
  ls tests test >/dev/null 2>&1 && gate "pytest" "${py_run}pytest -q"
fi

[ -f go.mod ] && { gate "go vet" "go vet ./..."; gate "go test" "go test ./..."; }
[ -f Cargo.toml ] && { gate "clippy" "cargo clippy -q --all-targets -- -D warnings"; gate "cargo test" "cargo test -q"; }

# Hygiene checks on changed files vs main (or all tracked files if no main)
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  base=$(git merge-base HEAD main 2>/dev/null || git merge-base HEAD master 2>/dev/null || echo "")
  if [ -n "$base" ]; then changed=$( { git diff --name-only "$base"; git diff --name-only; git ls-files --others --exclude-standard; } | sort -u)
  else changed=$( { git diff --name-only; git ls-files --others --exclude-standard; } | sort -u); fi
  src=$(printf '%s\n' $changed | grep -Ev '(^|/)(\.forge|node_modules|dist|build|vendor)/|\.(md|lock|json|ya?ml)$' | while read -r f; do [ -f "$f" ] && echo "$f"; done)
  if [ -n "$src" ]; then
    gate "no TODO/FIXME in changed code" "! grep -nE '\\b(TODO|FIXME|XXX|HACK)\\b' $(echo $src)"
    gate "no debug leftovers" "! grep -nE '(console\\.log\\(|debugger;|\\bprint\\(\\s*[\"'\'']DEBUG|binding\\.pry|var_dump\\()' $(echo $src | tr ' ' '\n' | grep -Ev '(test|spec|scripts?/|cli)' | tr '\n' ' ') /dev/null"
    gate "no hardcoded secrets" "! grep -nE '(sk_live_[0-9A-Za-z]{10,}|AKIA[0-9A-Z]{16}|ghp_[0-9A-Za-z]{30,}|-----BEGIN [A-Z ]*PRIVATE KEY-----)' $(echo $src)"
  fi
fi

echo
echo "===== saas-forge quality gate ====="
if [ ${#results[@]} -eq 0 ]; then echo "No gates detected. Add lint/typecheck/test scripts, or tell saas-forge the commands."; echo NONE > "$logdir/last-result"; exit 1; fi
printf '%s\n' "${results[@]}"
if [ $failed -eq 0 ]; then echo "RESULT: ALL GATES PASSED"; echo PASS > "$logdir/last-result"; else echo "RESULT: GATES FAILED"; echo FAIL > "$logdir/last-result"; fi
rm -f "$logdir/stop-blocks"
exit $failed
