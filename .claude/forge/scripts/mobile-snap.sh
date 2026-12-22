#!/usr/bin/env bash
# Screenshot a running iOS Simulator and/or Android emulator (free, local).
# Usage: mobile-snap.sh <outdir> [name]
set -u
out="${1:?outdir required}"; name="${2:-screen}"; mkdir -p "$out"; ok=0
if command -v xcrun >/dev/null 2>&1 && xcrun simctl list devices booted 2>/dev/null | grep -q Booted; then
  xcrun simctl io booted screenshot "$out/${name}-ios.png" >/dev/null 2>&1 && { echo "✔ $out/${name}-ios.png"; ok=1; }
fi
if command -v adb >/dev/null 2>&1 && adb get-state >/dev/null 2>&1; then
  adb exec-out screencap -p > "$out/${name}-android.png" 2>/dev/null && [ -s "$out/${name}-android.png" ] && { echo "✔ $out/${name}-android.png"; ok=1; }
fi
[ $ok -eq 1 ] || echo "No booted iOS Simulator or Android emulator found. Start one (Xcode Simulator / Android Studio emulator), launch the app, then retry." >&2
echo "Open the PNGs with the Read tool to inspect them."
exit 0
