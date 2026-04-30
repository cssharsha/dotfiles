#!/usr/bin/env bash
set -euo pipefail

# Determine current tmux session name
session=$(tmux display-message -p '#S' 2>/dev/null || echo "")
name_lc=$(printf "%s" "$session" | tr '[:upper:]' '[:lower:]')

icon=""
case "$name_lc" in
  *gemini*|*claude*|*openai*|*llm*|*ai*) icon="🤖" ;;        # AI helper
  *build*|*ci*|*compile*) icon="" ;; # gear
  *docker*|*container*) icon="" ;;
  *k8*|*kube*|*kubernetes*) icon="☸" ;;
  *python*|*py*) icon="" ;;
  *node*|*npm*|*yarn*) icon="" ;;
  *git*|*repo*) icon="" ;;
  *db*|*pgsql*|*mysql*|*mongo*) icon="" ;;
  *ssh*|*remote*) icon="" ;;
esac

if [ -n "$icon" ]; then
  printf "%s %s" "$icon" "$session"
else
  printf "%s" "$session"
fi

