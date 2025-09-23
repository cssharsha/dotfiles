#!/usr/bin/env bash
set -euo pipefail

cache="/tmp/tmux_cpu_prev.$UID"

read_cpu() {
  # Read aggregate CPU line from /proc/stat
  # Fields: user nice system idle iowait irq softirq steal guest guest_nice
  read _ user nice system idle iowait irq softirq steal guest guest_nice < /proc/stat
  idle_all=$((idle + iowait))
  non_idle=$((user + nice + system + irq + softirq + steal))
  total=$((idle_all + non_idle))
  printf "%s %s\n" "$total" "$idle_all"
}

calc_pct() {
  local pt=$1 pi=$2 ct=$3 ci=$4
  local totald=$((ct - pt))
  local idled=$((ci - pi))
  if [ "$totald" -le 0 ]; then
    echo "0"
    return
  fi
  # scale by 100 with two decimals
  awk -v t="$totald" -v i="$idled" 'BEGIN{printf "%.0f", (t - i) * 100 / t}'
}

if [ -r "$cache" ]; then
  read prev_total prev_idle < "$cache" || true
else
  # No previous sample: take two quick samples to estimate
  read pt pi < <(read_cpu)
  sleep 0.2
  read ct ci < <(read_cpu)
  pct=$(calc_pct "$pt" "$pi" "$ct" "$ci")
  printf "%s %s\n" "$ct" "$ci" > "$cache" 2>/dev/null || true
  echo "CPU ${pct}%"
  exit 0
fi

read ct ci < <(read_cpu)
pct=$(calc_pct "$prev_total" "$prev_idle" "$ct" "$ci")
printf "%s %s\n" "$ct" "$ci" > "$cache" 2>/dev/null || true

# Icon configurable via @icon_cpu; default to a CPU glyph
icon=$(tmux show-option -gqv @icon_cpu 2>/dev/null || true)
[ -n "${icon:-}" ] || icon=""
echo "${icon} ${pct}%"
