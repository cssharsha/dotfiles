#!/usr/bin/env bash
set -euo pipefail

cmd=$(echo "${1:-}" | tr '[:upper:]' '[:lower:]')
win=$(echo "${2:-}" | tr '[:upper:]' '[:lower:]')

pick() {
  echo -n "$1"
  exit 0
}

# Prefer command; fall back to window name
key="$cmd $win"

case "$key" in
  *nvim*|*vim*) pick "" ;;           # Vim/Neovim
  *emacs*) pick "" ;;                # Emacs (NF alternative)
  *zsh*|*bash*|*fish*|*sh*) pick "" ;; # Shell
  *ssh*|*remote*) pick "" ;;
  *htop*|*btop*|*top*) pick "" ;;     # System monitor
  *python*|*ipython*) pick "" ;;
  *node*|*npm*|*yarn*|*pnpm*) pick "" ;;
  *go*|*golang*) pick "" ;;
  *cargo*|*rustc*|*rust*) pick "" ;;
  *docker*|*compose*) pick "" ;;
  *kubectl*|*kube*|*k9s*) pick "☸" ;;
  *psql*|*mysql*|*mariadb*|*redis*|*mongo*|*sqlite*) pick "" ;;
  *git*|*lazygit*|*tig*) pick "" ;;
  *fzf*|*find*) pick "" ;;           # Search
  *make*|*build*|*compile*) pick "" ;;# Build
  *python3*|*pytest*) pick "" ;;
  *java*|*mvn*|*gradle*) pick "" ;;
  *ruby*|*rails*|*rake*) pick "" ;;
  *perl*) pick "" ;;
  *php*) pick "" ;;
  *lua*) pick "" ;;
  *clang*|*gcc*|*g++*|*cc*) pick "" ;;
  *wget*|*curl*) pick "" ;;
esac

# Default
echo -n ""

