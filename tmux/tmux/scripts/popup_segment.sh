#!/usr/bin/env bash
set -euo pipefail

session=${1:-$(tmux display-message -p '#S' 2>/dev/null || echo "")}
name_lc=$(printf "%s" "$session" | tr '[:upper:]' '[:lower:]')

# Determine icon (reuse popup_status mapping)
icon=$(/home/sree/dotfiles/tmux/scripts/popup_status.sh "$session" 2>/dev/null || true)
[ -n "${icon:-}" ] || icon=""

# Determine bar background from tmux, fallback to theme bg
barbg=$(tmux show -g status-style 2>/dev/null | sed -n 's/.*bg=\([^,]*\).*/\1/p')
[ -n "${barbg:-}" ] || barbg="#262626"  # colour235 - dark gray background

# Choose a segment color based on session name (Powerline Double Magenta theme)
seg="#af005f" # default magenta (colour125)
case "$name_lc" in
  *gemini*|*claude*|*openai*|*llm*|*ai*) seg="#af00ff" ;;   # colour129 - light magenta
  *build*|*ci*|*compile*) seg="#af5fff" ;;                  # colour135 - bright magenta
  *docker*|*container*) seg="#af005f" ;;                    # colour125 - magenta
  *k8*|*kube*|*kubernetes*) seg="#af00ff" ;;                # colour129 - light magenta
  *python*|*py*) seg="#8a8a8a" ;;                           # colour245 - light gray
  *node*|*npm*|*yarn*) seg="#af5fff" ;;                     # colour135 - bright magenta
  *git*|*repo*) seg="#af00af" ;;                            # colour127 - deep magenta
  *db*|*pgsql*|*mysql*|*mongo*) seg="#af5fff" ;;            # colour135 - bright magenta
  *ssh*|*remote*) seg="#af00af" ;;                          # colour127 - deep magenta
esac

icon_fg="#121212"   # colour233 - dark gray foreground

printf "#[fg=%s,bg=%s]%s " "$seg" "$icon_fg" "$icon"
