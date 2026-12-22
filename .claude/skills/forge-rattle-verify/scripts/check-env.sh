#!/usr/bin/env bash
# Checks whether this machine can run Anthropic's Rattle research preview.
set -u
ok=1
os=$(uname -s); arch=$(uname -m)
echo "OS: $os  ARCH: $arch"
[ "$os" = "Linux" ] || { echo "✘ Rattle needs Linux (found $os)"; ok=0; }
[ "$arch" = "x86_64" ] || { echo "✘ Rattle needs x86-64 (found $arch)"; ok=0; }
if [ -r /proc/cpuinfo ] && grep -qw avx2 /proc/cpuinfo; then echo "✔ AVX2"; else echo "✘ AVX2 not detected"; ok=0; fi
if [ -r /proc/meminfo ]; then
  mem_gb=$(awk '/MemTotal/ {printf "%d", $2/1024/1024}' /proc/meminfo)
  echo "RAM: ${mem_gb} GiB"
  [ "$mem_gb" -ge 15 ] || { echo "✘ Rattle examples need ~16 GiB RAM"; ok=0; }
fi
command -v gcc >/dev/null && echo "✔ gcc" || { echo "✘ gcc missing"; ok=0; }
if command -v bazelisk >/dev/null || command -v bazel >/dev/null; then echo "✔ bazel/bazelisk"; else echo "✘ bazelisk missing (npm i -g @bazel/bazelisk)"; ok=0; fi
free_gb=$(df -Pk "${HOME}" | awk 'NR==2 {printf "%d", $4/1024/1024}')
echo "Free disk in \$HOME: ${free_gb} GiB (need ~10)"
[ "$free_gb" -ge 10 ] || ok=0
if [ $ok -eq 1 ]; then echo "RESULT: supported"; else echo "RESULT: unsupported — write invariants + property-based tests only"; fi
exit 0
