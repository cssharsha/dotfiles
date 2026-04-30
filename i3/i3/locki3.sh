#!/usr/bin/env bash
# Lock screen using pre-blurred wallpaper baked by setwall.sh. No screen grab → instant.

LOCK_IMG_FILE="$HOME/.cache/wal/lockscreen.png"

if [[ -f "$LOCK_IMG_FILE" ]]; then
    LOCK_IMG=(-i "$LOCK_IMG_FILE")
else
    LOCK_IMG=()
fi

i3lock "${LOCK_IMG[@]}" --color=000000ff -b -f -C -k -S 1 \
    --time-color=F5F5DCFF --time-size=65 --time-pos="w/2:h/2" --date-size=35 --date-color=F5F5DCFF
