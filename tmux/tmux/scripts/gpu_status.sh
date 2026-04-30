#!/usr/bin/env bash
set -euo pipefail

if ! command -v nvidia-smi >/dev/null 2>&1; then
  exit 0
fi

out=$(nvidia-smi --query-gpu=utilization.gpu,memory.used,memory.total --format=csv,noheader,nounits 2>/dev/null | head -n1 || true)
if [ -z "${out:-}" ]; then
  exit 0
fi

IFS=',' read -r util used total <<<"$out"
# trim whitespace
util=${util//[[:space:]]/}
used=${used//[[:space:]]/}
total=${total//[[:space:]]/}

used_gb=$(awk -v u="$used" 'BEGIN{printf "%.1f", u/1024}')
total_gb=$(awk -v t="$total" 'BEGIN{printf "%.1f", t/1024}')
mem_pct=$(awk -v u="$used" -v t="$total" 'BEGIN{ if (t>0) printf "%.0f", (u*100)/t; else print "0" }')

# Icon configurable via @icon_gpu; default to a GPU glyph (may require recent Nerd Font)
icon=$(tmux show-option -gqv @icon_gpu 2>/dev/null || true)
[ -n "${icon:-}" ] || icon="󰍛"

printf "%s %s%% | %s%%" "$icon" "$util" "$mem_pct"
