#!/usr/bin/env bash
# PreToolUse(Bash): block destructive or secret-leaking shell commands.
# Exit 2 = block; stderr is shown to Claude so it can choose a safer path.
set -u
. "$(dirname "$0")/lib.sh"
input=$(cat)
cmd=$(json_get "$input" "tool_input.command")
[ -z "$cmd" ] && exit 0

block() { echo "saas-forge guard blocked this command: $1. Ask the user to run it themselves if it is really intended." >&2; exit 2; }

# Normalise whitespace for matching
c=$(printf '%s' "$cmd" | tr '\n' ' ' | tr -s ' ')

# Filesystem destruction
echo "$c" | grep -Eq 'rm +-[a-zA-Z]*[rf][a-zA-Z]* +(/|~|\$HOME|/\*|\.\.?/?)( |$)' && block "recursive delete of root/home/parent directory"
echo "$c" | grep -Eq '(^| )(mkfs|dd +if=.*of=/dev/|shred +)' && block "disk-level destructive command"
echo "$c" | grep -Eq ':\(\)\s*\{\s*:\|:&\s*\};:' && block "fork bomb"
echo "$c" | grep -Eq 'chmod +-R +777 +/' && block "recursive chmod 777 on root"

# Git history destruction / publishing
echo "$c" | grep -Eq 'git +push +.*(--force|-f)( |$).*(main|master|production|prod)' && block "force push to a protected branch"
echo "$c" | grep -Eq 'git +push +.*(main|master|production|prod).*(--force|-f)( |$)' && block "force push to a protected branch"
echo "$c" | grep -Eq 'git +reset +--hard +(origin/)?(main|master)' && block "hard reset onto main"
echo "$c" | grep -Eq 'git +clean +-[a-zA-Z]*f[a-zA-Z]*d' && block "git clean -fd deletes untracked work"

# Databases
echo "$c" | grep -Eiq '(drop +(database|schema)|drop +table|truncate +table)' && \
  echo "$c" | grep -Eiq '(prod|production|DATABASE_URL)' && block "destructive SQL against a non-local database"
echo "$c" | grep -Eiq '(prisma +migrate +reset|prisma +db +push +--force-reset|rails +db:drop|manage\.py +flush)' && \
  echo "$c" | grep -Eiq '(prod|production)' && block "database reset against production"

# Secrets
echo "$c" | grep -Eq '(cat|less|more|head|tail|bat|cp|scp|curl.*-d *@) +[^|;]*\.env(\.[a-z]+)?( |$)' && \
  ! echo "$c" | grep -Eq '\.env\.(example|sample|template)' && block "reading or sending a .env file (secrets)"
echo "$c" | grep -Eq '(printenv|env)( *$| *\|)' && block "dumping all environment variables (may contain secrets)"
echo "$c" | grep -Eq '(~|\$HOME)/\.(ssh|aws|config/gcloud)/' && block "accessing credential directories"

# Remote code piping
echo "$c" | grep -Eq '(curl|wget)[^|]*\| *(sudo +)?(ba|z)?sh' && block "piping a remote script into a shell"

# Paid model training / cloud GPU jobs (saas-forge trains on local compute only)
echo "$c" | grep -Eiq '(fine_tuning\.jobs|fine-tuning/jobs|fine_tunes?\.create|/v1/fine_tuning|finetune.*\bcreate\b|sagemaker.*(create-training-job|\.fit\(|estimator)|gcloud +ai +(custom-jobs|hp-tuning-jobs)|gcloud +ai-platform +jobs|az +ml +job +create|modal +(run|deploy)|runpodctl|replicate +(train|trainings)|together +fine-tuning|lambda +cloud|paperspace|vastai +(create|launch)|sky +launch)' && \
  block "paid/cloud model training or GPU job (saas-forge only trains on this machine; use classic ML, a smaller local model, prompting or RAG)"

# Deploys / publishing
echo "$c" | grep -Eq '(npm|pnpm|yarn) +publish|vercel +--prod|fly +deploy|kubectl +(apply|delete).*(prod|production)|terraform +(apply|destroy)' && \
  block "deploy/publish command (the agent never deploys)"

exit 0
