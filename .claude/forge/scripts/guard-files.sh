#!/usr/bin/env bash
# PreToolUse(Write|Edit): protect secrets, lockfiles and generated files; block hardcoded secrets.
set -u
. "$(dirname "$0")/lib.sh"
input=$(cat)
file=$(json_get "$input" "tool_input.file_path")
[ -z "$file" ] && exit 0
base=$(basename "$file")

block() { echo "saas-forge guard: $1" >&2; exit 2; }

case "$base" in
  .env|.env.local|.env.production|.env.development|.env.staging)
    block "do not write real .env files. Put variable NAMES in .env.example and tell the user which values to set." ;;
  package-lock.json|pnpm-lock.yaml|yarn.lock|poetry.lock|Cargo.lock|go.sum|uv.lock|bun.lockb)
    block "do not hand-edit lockfiles; run the package manager instead." ;;
  *.pem|*.key|id_rsa|id_ed25519)
    block "do not write private keys." ;;
esac

# Scan new content for obvious live secrets.
content=$(json_get "$input" "tool_input.content")
[ -z "$content" ] && content=$(json_get "$input" "tool_input.new_string")
if [ -n "$content" ]; then
  if printf '%s' "$content" | grep -Eq '(sk_live_[0-9A-Za-z]{10,}|rk_live_[0-9A-Za-z]{10,}|AKIA[0-9A-Z]{16}|ghp_[0-9A-Za-z]{30,}|xox[baprs]-[0-9A-Za-z-]{10,}|-----BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY-----|AIza[0-9A-Za-z_-]{35})'; then
    block "content looks like a live secret/API key. Read it from an environment variable instead."
  fi
fi
exit 0
