#!/bin/bash
# Rofi wallpaper picker for i3+X11. Selected image is piped into setwall.sh.

WALL_DIR="${WALL_DIR:-$HOME/Pictures/wallpapers}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROFI_THEME="$HOME/.config/rofi/config-wallpaper.rasi"

if [ ! -d "$WALL_DIR" ]; then
    notify-send "Wallpaper picker" "Directory not found: $WALL_DIR"
    exit 1
fi

# Build a newline-separated "name\0icon\x1f<path>" feed for rofi.
selected=$(
    find -L "$WALL_DIR" -type f \
        \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) \
        | sort \
        | while IFS= read -r f; do
            printf '%s\0icon\x1f%s\n' "$(basename "$f")" "$f"
        done \
        | rofi -dmenu -i -p "Wallpaper" -theme "$ROFI_THEME" -show-icons
)

[ -z "$selected" ] && exit 0

# Reverse-lookup the full path from the basename rofi printed.
fullpath=$(find -L "$WALL_DIR" -type f -name "$selected" | head -n1)
[ -z "$fullpath" ] && exit 1

exec "$SCRIPT_DIR/setwall.sh" "$fullpath"
