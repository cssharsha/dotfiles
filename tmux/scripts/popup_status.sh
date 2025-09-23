#!/usr/bin/env bash
set -euo pipefail

# Determine current tmux session name
session=${1:-}
if [ -z "$session" ]; then
  session=$(tmux display-message -p '#S' 2>/dev/null || echo "")
fi

name_lc=$(printf "%s" "$session" | tr '[:upper:]' '[:lower:]')

# Pick an icon based on common keywords
icon=""
case "$name_lc" in
  *gemini*|*claude*|*openai*|*llm*|*ai*) icon="󱚟" ;;        # AI helper
  *build*|*ci*|*compile*) icon="" ;; # gear
  *docker*|*container*) icon="" ;;   # docker
  *k8*|*kube*|*kubernetes*) icon="☸" ;; # k8s helm (fallback unicode)
  *python*|*py*) icon="" ;;   # python (nf-dev-python; may fallback)
  *node*|*npm*|*yarn*) icon="" ;;   # node (nf-dev-nodejs; may fallback)
  *git*|*repo*) icon="" ;;    # github/generic git
  *db*|*pgsql*|*mysql*|*mongo*) icon="" ;; # database
  *ssh*|*remote*) icon="" ;;   # terminal
esac

printf "%s" "${icon:-}"
