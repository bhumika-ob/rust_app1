#!/usr/bin/env bash
# Screenshot a URL at mobile, tablet and desktop sizes with Playwright.
# Usage: ux-snap.sh <url> <outdir> [name]
# Uses the project's Playwright if installed, otherwise npx playwright.
set -u
url="${1:?url required}"; out="${2:?outdir required}"; name="${3:-$(echo "$url" | sed -E 's#^[a-z]+://##; s#[^a-zA-Z0-9]+#-#g; s#-+$##' | cut -c1-60)}"
mkdir -p "$out"
root="${CLAUDE_PROJECT_DIR:-$PWD}"
if [ -x "$root/node_modules/.bin/playwright" ]; then pw="$root/node_modules/.bin/playwright"
elif command -v npx >/dev/null 2>&1; then pw="npx --yes playwright"
else echo "Playwright not available (no node/npx). Skipping screenshots." >&2; exit 0; fi

ok=0
for vp in "mobile:390,844" "tablet:820,1180" "desktop:1440,900"; do
  label="${vp%%:*}"; size="${vp#*:}"
  file="$out/${name}-${label}.png"
  if $pw screenshot --viewport-size="$size" --full-page --wait-for-timeout=1500 "$url" "$file" >/dev/null 2>"$out/.snap-err.log"; then
    echo "✔ $file"; ok=$((ok+1))
  else
    if grep -qi "Executable doesn't exist\|install" "$out/.snap-err.log"; then
      echo "Browsers missing. Run once: $pw install chromium" >&2; break
    fi
    echo "✘ $label failed: $(tail -n 2 "$out/.snap-err.log")" >&2
  fi
done
# Dark-mode desktop variant
if [ $ok -gt 0 ]; then
  $pw screenshot --viewport-size=1440,900 --color-scheme=dark --full-page --wait-for-timeout=1500 "$url" "$out/${name}-desktop-dark.png" >/dev/null 2>&1 && echo "✔ $out/${name}-desktop-dark.png"
fi
rm -f "$out/.snap-err.log"
echo "Open the PNGs with the Read tool to inspect them."
exit 0
