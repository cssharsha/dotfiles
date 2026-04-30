#!/usr/bin/env bash
set -euo pipefail

session=${1:-$(tmux display-message -p '#S' 2>/dev/null || echo "")}

# Determine left content based on client prefix state
content=$(tmux display-message -p -t "$session" '#{?client_prefix,Ω,ω}' 2>/dev/null || echo "ω")

# Get bar background from global status-style or fallback
barbg=$(tmux show -g status-style 2>/dev/null | sed -n 's/.*bg=\([^,]*\).*/\1/p')
[ -n "${barbg:-}" ] || barbg="#1a1b26"

# Segment color (green capsule)
seg="#afff5f"

# Pick foreground for contrast against segment background
hex=${seg#\#}
if [ ${#hex} -eq 6 ]; then
  r=$((16#${hex:0:2}))
  g=$((16#${hex:2:2}))
  b=$((16#${hex:4:2}))
  brightness=$(( (299*r + 587*g + 114*b) / 1000 ))
else
  brightness=200
fi

fg="#1a1b26"

# Render bubble: left cap, content, right cap
printf "#[fg=%s,bg=%s]" "$seg" "$barbg"
printf "#[fg=%s,bg=%s]%s" "$fg" "$seg" "$content"
printf "#[fg=%s,bg=%s]#[default]" "$seg" "$barbg"

