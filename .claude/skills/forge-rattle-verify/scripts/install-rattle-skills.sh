#!/usr/bin/env bash
# Fetches Anthropic's Rattle repo and installs the Agent Skills it ships into
# this project's .claude/skills/ (or ~/.claude/skills with --user).
# Only run after the user agreed to download github.com/anthropics/rattle.
set -euo pipefail

REPO_URL="https://github.com/anthropics/rattle.git"
CACHE="${HOME}/.cache/saas-forge/rattle"
DEST="${CLAUDE_PROJECT_DIR:-$PWD}/.claude/skills"
IF_MISSING=0
for a in "$@"; do
  case "$a" in --user) DEST="${HOME}/.claude/skills";; --if-missing) IF_MISSING=1;; esac
done
if [ $IF_MISSING -eq 1 ] && [ -f "$DEST/rattle/SKILL.md" ] && [ -d "$CACHE/.git" ]; then
  echo "Rattle skills already installed in $DEST (cache: $CACHE). Nothing to do."
  exit 0
fi

command -v git >/dev/null || { echo "git is required" >&2; exit 1; }

if [ -d "$CACHE/.git" ]; then
  echo "Updating $CACHE"
  git -C "$CACHE" pull --ff-only --quiet || echo "warn: could not update; using cached copy"
else
  echo "Cloning $REPO_URL (shallow) into $CACHE"
  mkdir -p "$(dirname "$CACHE")"
  git clone --depth 1 --quiet "$REPO_URL" "$CACHE"
fi
echo "Rattle commit: $(git -C "$CACHE" rev-parse --short HEAD)"

mkdir -p "$DEST"
found=0
# Agent Skills are folders containing a SKILL.md. Skip vendored/third-party dirs.
while IFS= read -r skill_md; do
  dir=$(dirname "$skill_md")
  name=$(basename "$dir")
  case "$dir" in *node_modules*|*third_party*|*/.git/*) continue;; esac
  target="$DEST/rattle-$name"
  [ "${name#rattle}" != "$name" ] && target="$DEST/$name"
  rm -rf "$target"
  cp -R "$dir" "$target"
  echo "✔ installed skill: $(basename "$target")  (from ${dir#$CACHE/})"
  found=$((found+1))
done < <(find "$CACHE" -name SKILL.md -not -path '*/.git/*' 2>/dev/null)

if [ "$found" -eq 0 ]; then
  echo "No SKILL.md found in the repo. Read $CACHE/rattle/README.md for where the skills live." >&2
  exit 1
fi
echo "Installed $found skill(s) into $DEST. Run /reload-skills (or start a new session) or start a new session."
echo "Language guide: $CACHE/rattle/docs/GUIDE.md"
