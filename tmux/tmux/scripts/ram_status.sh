#!/usr/bin/env bash
set -euo pipefail

meminfo=/proc/meminfo
total_kb=$(awk '/^MemTotal:/ {print $2}' "$meminfo")
avail_kb=$(awk '/^MemAvailable:/ {print $2}' "$meminfo")

if [ -z "${total_kb:-}" ] || [ -z "${avail_kb:-}" ]; then
  exit 0
fi

used_kb=$(( total_kb - avail_kb ))

used_gb=$(awk -v k="$used_kb" 'BEGIN{printf "%.1f", k/1024/1024}')
total_gb=$(awk -v k="$total_kb" 'BEGIN{printf "%.1f", k/1024/1024}')

pct=$(awk -v u="$used_kb" -v t="$total_kb" 'BEGIN{printf "%.0f", (u*100)/t}')

# Icon configurable via @icon_ram; default to a distinct RAM glyph
icon=$(tmux show-option -gqv @icon_ram 2>/dev/null || true)
[ -n "${icon:-}" ] || icon=""

printf "%s %s%%" "$icon" "$pct"
