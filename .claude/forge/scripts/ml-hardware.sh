#!/usr/bin/env bash
# Reports local compute available for free training.
set -u
echo "OS: $(uname -s) $(uname -m)"
if command -v nproc >/dev/null; then echo "CPU cores: $(nproc)"; elif command -v sysctl >/dev/null; then echo "CPU cores: $(sysctl -n hw.ncpu 2>/dev/null)"; fi
if [ -r /proc/meminfo ]; then awk '/MemTotal/ {printf "RAM: %d GiB\n", $2/1024/1024}' /proc/meminfo
elif command -v sysctl >/dev/null; then echo "RAM: $(( $(sysctl -n hw.memsize 2>/dev/null || echo 0) / 1073741824 )) GiB"; fi
if command -v nvidia-smi >/dev/null 2>&1; then
  echo "NVIDIA GPU:"; nvidia-smi --query-gpu=name,memory.total --format=csv,noheader 2>/dev/null | sed 's/^/  /'
  echo "VERDICT: GPU available — classic ML + small LoRA fine-tunes (see ml-training.md size table)"
elif [ "$(uname -s)" = "Darwin" ] && [ "$(uname -m)" = "arm64" ]; then
  echo "Apple Silicon: yes (MLX / PyTorch MPS)"
  echo "VERDICT: classic ML + small model fine-tunes with MLX if RAM allows"
else
  echo "GPU: none detected"
  echo "VERDICT: CPU only — classic ML (scikit-learn, LightGBM, XGBoost) and tiny neural nets"
fi
free_gb=$(df -Pk "${CLAUDE_PROJECT_DIR:-$PWD}" | awk 'NR==2 {printf "%d", $4/1024/1024}')
echo "Free disk: ${free_gb} GiB"
