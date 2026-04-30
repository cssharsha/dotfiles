#!/usr/bin/env bash
ICON="${LOCK_ICON:-$HOME/Pictures/lock-icon.png}"
TMP="/tmp/sreelock.png"
if [[ -f "$ICON" ]] && magick "$ICON" -resize 50% "$TMP" 2>/dev/null; then
    LOCK_IMG=(-i "$TMP")
else
    LOCK_IMG=()
fi
i3lock "${LOCK_IMG[@]}" --color=00000000 -b -f -C -k -S 1 \
    --time-color=F5F5DCFF --time-size=65 --time-pos="w/2:h/2" --date-size=35 --date-color=F5F5DCFF
