#!/usr/bin/env bash
# PostToolUse(Write|Edit): format the touched file with the project's own formatter, if present.
# Never fails the tool call.
set -u
. "$(dirname "$0")/lib.sh"
input=$(cat)
file=$(json_get "$input" "tool_input.file_path")
[ -z "$file" ] || [ ! -f "$file" ] && exit 0
root=$(project_dir)
cd "$root" 2>/dev/null || exit 0

case "$file" in
  *.ts|*.tsx|*.js|*.jsx|*.mjs|*.cjs|*.json|*.css|*.scss|*.md|*.mdx|*.html|*.vue|*.svelte|*.yml|*.yaml)
    if [ -x node_modules/.bin/biome ] && ls biome.json* >/dev/null 2>&1; then
      node_modules/.bin/biome format --write "$file" >/dev/null 2>&1
    elif [ -x node_modules/.bin/prettier ]; then
      node_modules/.bin/prettier --write --log-level silent "$file" >/dev/null 2>&1
    fi ;;
  *.py)
    if command -v ruff >/dev/null 2>&1; then ruff format -q "$file" 2>/dev/null; ruff check --fix -q "$file" >/dev/null 2>&1
    elif command -v black >/dev/null 2>&1; then black -q "$file" 2>/dev/null; fi ;;
  *.go)  command -v gofmt >/dev/null 2>&1 && gofmt -w "$file" 2>/dev/null ;;
  *.rs)  command -v rustfmt >/dev/null 2>&1 && rustfmt -q "$file" 2>/dev/null ;;
  *.rb)  [ -x bin/rubocop ] && bin/rubocop -a "$file" >/dev/null 2>&1 ;;
  *.php) [ -x vendor/bin/pint ] && vendor/bin/pint "$file" >/dev/null 2>&1 ;;
esac
exit 0
