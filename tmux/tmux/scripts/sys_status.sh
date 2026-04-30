#!/usr/bin/env bash
set -euo pipefail

# Configurable icon for combined system status
icon=$(tmux show-option -gqv @icon_sys 2>/dev/null || true)
[ -n "${icon:-}" ] || icon="󰻠"  # performance chart

# CPU percent (reuse /proc/stat delta method)
cache="/tmp/tmux_sys_cpu_prev.$UID"
read_cpu() {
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
  if [ "$totald" -le 0 ]; then echo 0; return; fi
  awk -v t="$totald" -v i="$idled" 'BEGIN{printf "%.0f", (t - i) * 100 / t}'
}

if [ -r "$cache" ]; then
  read prev_total prev_idle < "$cache" || { prev_total=0; prev_idle=0; }
else
  read prev_total prev_idle < <(read_cpu)
  sleep 0.2
fi

read cur_total cur_idle < <(read_cpu)
cpu_pct=$(calc_pct "$prev_total" "$prev_idle" "$cur_total" "$cur_idle")
printf "%s %s\n" "$cur_total" "$cur_idle" > "$cache" 2>/dev/null || true

# RAM percent from /proc/meminfo
meminfo=/proc/meminfo
total_kb=$(awk '/^MemTotal:/ {print $2}' "$meminfo")
avail_kb=$(awk '/^MemAvailable:/ {print $2}' "$meminfo")
if [ -n "${total_kb:-}" ] && [ -n "${avail_kb:-}" ]; then
  used_kb=$(( total_kb - avail_kb ))
  ram_pct=$(awk -v u="$used_kb" -v t="$total_kb" 'BEGIN{printf "%.0f", (u*100)/t}')
else
  ram_pct="0"
fi

printf "%s %s%% | %s%%" "$icon" "$cpu_pct" "$ram_pct"

