#!/usr/bin/env bash
set -euo pipefail

# Ensure we're inside a Git work tree
if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  exit 0
fi

# Resolve repo toplevel to key the cache
toplevel=$(git rev-parse --show-toplevel 2>/dev/null || echo "")
[ -n "$toplevel" ] || exit 0

# Read custom interval from tmux option, default 10s
interval=$(tmux show-option -gqv @git_segment_interval 2>/dev/null || true)
[ -n "${interval:-}" ] || interval=10

# Cache file per repo + user
uid=${UID:-$(id -u)}
hash=$(printf "%s" "$toplevel" | cksum | awk '{print $1}')
cache="/tmp/tmux_git_status_${uid}_${hash}.cache"

now=$(date +%s)
mtime=$(stat -c %Y "$cache" 2>/dev/null || echo 0)
age=$(( now - mtime ))

if [ -f "$cache" ] && [ "$age" -lt "$interval" ]; then
  cat "$cache"
  exit 0
fi

# Current branch or short SHA if detached
branch=$(git symbolic-ref --short -q HEAD 2>/dev/null || git rev-parse --short HEAD 2>/dev/null || echo "")

# Sum additions/removals for staged and unstaged diffs
sum_numstat() {
  awk '($1 ~ /^[0-9]+$/ && $2 ~ /^[0-9]+$/) { add+=$1; rem+=$2 } END { printf "%d %d", add+0, rem+0 }'
}

read -r a1 r1 <<< "$(git diff --numstat 2>/dev/null | sum_numstat || echo '0 0')"
read -r a2 r2 <<< "$(git diff --numstat --cached 2>/dev/null | sum_numstat || echo '0 0')"

a1=${a1:-0}; r1=${r1:-0}; a2=${a2:-0}; r2=${r2:-0}
adds=$(( a1 + a2 ))
rems=$(( r1 + r2 ))

# Cool git branch icon (Nerd Font Octicons branch). Fallback to text if not supported.
icon=""

out=""
if [ -n "$branch" ]; then
  out=$(printf "%s %s +%d -%d" "$icon" "$branch" "$adds" "$rems")
fi

# Write cache atomically
tmp="${cache}.tmp"
printf "%s" "$out" > "$tmp" 2>/dev/null || true
mv -f "$tmp" "$cache" 2>/dev/null || true

printf "%s" "$out"
