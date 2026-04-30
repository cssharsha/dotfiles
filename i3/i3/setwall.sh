#!/bin/bash
# Set wallpaper + regenerate color theme + restart everything that consumes it.
# Pipeline: wallust → ~/.cache/wal → i3/polybar color generators → reload.

set -e

WALLPAPER="$1"
if [ -z "$WALLPAPER" ] || [ ! -f "$WALLPAPER" ]; then
    echo "Usage: $0 /path/to/wallpaper.{jpg,png}"
    exit 1
fi

mkdir -p "$HOME/.cache/wal"

echo "Applying wallpaper with feh..."
feh --bg-fill "$WALLPAPER"

echo "Recording current wallpaper..."
echo "$WALLPAPER" > "$HOME/.cache/current_wallpaper"

echo "Generating color scheme with wallust..."
wallust run "$WALLPAPER" -q

echo "Generating i3 color variables..."
~/.config/i3/generate_i3_wal_colors.sh

echo "Generating polybar color variables..."
~/.config/i3/generate_polybar_wal_colors.sh

echo "Loading Xresources..."
xrdb -merge ~/.cache/wal/colors.Xresources

echo "Pre-blurring wallpaper for lock screen..."
IM_BIN="$(command -v magick || command -v convert)"
if [ -n "$IM_BIN" ]; then
    LOCK_BG="$HOME/.cache/wal/wallpaper_blur.png"
    LOCK_OUT="$HOME/.cache/wal/lockscreen.png"
    LOCK_ICON="${LOCK_ICON:-$HOME/Pictures/lock-icon.png}"
    # Fast pseudo-blur via downscale/upscale; runs on the wallpaper, not a screen grab.
    "$IM_BIN" "$WALLPAPER" -filter Gaussian -resize 20% -resize 500% "$LOCK_BG" 2>/dev/null || true
    if [ -f "$LOCK_BG" ] && [ -f "$LOCK_ICON" ]; then
        "$IM_BIN" "$LOCK_BG" "$LOCK_ICON" -gravity center -composite "$LOCK_OUT" 2>/dev/null || cp "$LOCK_BG" "$LOCK_OUT"
    elif [ -f "$LOCK_BG" ]; then
        cp "$LOCK_BG" "$LOCK_OUT"
    fi
fi

if command -v betterlockscreen >/dev/null 2>&1; then
    echo "Updating betterlockscreen cache..."
    betterlockscreen -u "$WALLPAPER" --fx blur || true
fi

echo "Reloading i3 (picks up new colors)..."
i3-msg reload >/dev/null 2>&1 || true

echo "Restarting polybar..."
~/.config/polybar/launch.sh >/dev/null 2>&1 &

echo "Restarting dunst (picks up new colors)..."
killall -q dunst || true
dunst >/dev/null 2>&1 &

echo "Done."
