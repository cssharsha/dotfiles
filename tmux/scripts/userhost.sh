#!/usr/bin/env bash
set -euo pipefail

user=${USER:-$(whoami 2>/dev/null || echo "")}
host=$(hostname 2>/dev/null || echo "")

# Separator between user and host/icon (configurable via @userhost_sep)
sep=$(tmux show-option -gqv "@userhost_sep" 2>/dev/null || true)
[ -n "${sep:-}" ] || sep="»"

icon=""

# Detect WSL
if grep -qi microsoft /proc/sys/kernel/osrelease 2>/dev/null; then
  icon="" # Windows
fi

if [ -z "$icon" ] && [ -r /etc/os-release ]; then
  . /etc/os-release
  id_like_lc=$(echo "${ID_LIKE:-}" | tr '[:upper:]' '[:lower:]')
  id_lc=$(echo "${ID:-}" | tr '[:upper:]' '[:lower:]')
  name_lc=$(echo "${NAME:-}" | tr '[:upper:]' '[:lower:]')

  match="$id_like_lc $id_lc $name_lc"

  case "$match" in
    *ubuntu*) icon="" ;;    # Ubuntu
    *debian*) icon="" ;;    # Debian
    *arch*) icon="" ;;      # Arch Linux
    *manjaro*) icon="" ;;   # Manjaro
    *fedora*) icon="" ;;    # Fedora
    *rhel*|*redhat*) icon="" ;; # Red Hat
    *centos*) icon="" ;;    # CentOS
    *alpine*) icon="" ;;    # Alpine
    *opensuse*|*suse*) icon="" ;; # openSUSE
    *gentoo*) icon="" ;;    # Gentoo
    *nixos*) icon="" ;;     # NixOS
    *pop!*|*pop-os*) icon="" ;; # Pop!_OS
    *mint*) icon="" ;;      # Linux Mint
    *kali*) icon="" ;;      # Kali Linux
    *void*) icon="" ;;      # Void Linux
    *rocky*) icon="" ;;     # Rocky Linux (if available)
    *alma*) icon="" ;;      # AlmaLinux
  esac
fi

if [ -n "$icon" ]; then
  printf "%s %s %s" "$user" "$sep" "$icon"
else
  printf "%s %s %s" "$user" "$sep" "$host"
fi
