#!/usr/bin/env bash
set -euo pipefail

session=${1:-$(tmux display-message -p '#S' 2>/dev/null || echo "")}
name_lc=$(printf "%s" "$session" | tr '[:upper:]' '[:lower:]')

# Determine icon (reuse popup_status mapping)
icon=$(/home/sree/dotfiles/tmux/scripts/popup_status.sh "$session" 2>/dev/null || true)
[ -n "${icon:-}" ] || icon=""

# Determine bar background from tmux, fallback to theme bg
barbg=$(tmux show -g status-style 2>/dev/null | sed -n 's/.*bg=\([^,]*\).*/\1/p')
[ -n "${barbg:-}" ] || barbg="#1a1b26"

# Choose a segment color based on session name (Tokyonight-like)
seg="#7aa2f7" # default blue
case "$name_lc" in
  *gemini*|*claude*|*openai*|*llm*|*ai*) seg="#afff5f" ;;   # green
  *build*|*ci*|*compile*) seg="#e0af68" ;;                  # yellow/orange
  *docker*|*container*) seg="#7aa2f7" ;;                    # blue
  *k8*|*kube*|*kubernetes*) seg="#7dcfff" ;;                # cyan
  *python*|*py*) seg="#c0caf5" ;;                           # light blue
  *node*|*npm*|*yarn*) seg="#9ece6a" ;;                     # green
  *git*|*repo*) seg="#f7768e" ;;                            # red
  *db*|*pgsql*|*mysql*|*mongo*) seg="#e0af68" ;;            # yellow
  *ssh*|*remote*) seg="#bb9af7" ;;                          # purple
esac

icon_fg="#1a1b26"   # near-black from theme

printf "#[fg=%s,bg=%s]%s " "$seg" "$icon_fg" "$icon"
