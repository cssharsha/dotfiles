#!/bin/bash
# Custom lock script that takes per-monitor screenshots and blurs them

TEMP_DIR="/tmp"

# Get list of monitors
MONITORS=$(hyprctl monitors -j | jq -r '.[].name')

# Function to process each monitor in parallel
process_monitor() {
    local monitor=$1
    local screenshot="$TEMP_DIR/lockscreen_${monitor}.png"
    
    # Take screenshot and blur in one command (faster)
    # Try wayshot first (faster), fallback to grim
    if command -v wayshot >/dev/null 2>&1; then
        echo "Using wayshot for $monitor at $(date '+%H:%M:%S.%3N')" >> /tmp/screenshot_timing.log
        # Try GPU-accelerated blur first, fallback to CPU
        if command -v ffmpeg >/dev/null 2>&1; then
            # Try VAAPI (Intel/AMD), then NVENC (NVIDIA), then CPU
            if ffmpeg -hide_banner -f lavfi -i testsrc2=duration=1:size=32x32:rate=1 -vf hwupload,boxblur_vaapi=2:1,hwdownload,format=png -f null - 2>/dev/null; then
                wayshot --output "$monitor" --stdout | ffmpeg -hwaccel vaapi -hwaccel_output_format vaapi -i - -vf "hwupload,boxblur_vaapi=2:1,hwdownload,format=png" -y "$screenshot" 2>/dev/null
            elif ffmpeg -hide_banner -f lavfi -i testsrc2=duration=1:size=32x32:rate=1 -vf hwupload_cuda,boxblur_cuda=2:1,hwdownload,format=png -f null - 2>/dev/null; then
                wayshot --output "$monitor" --stdout | ffmpeg -hwaccel cuda -hwaccel_output_format cuda -i - -vf "hwupload_cuda,boxblur_cuda=2:1,hwdownload,format=png" -y "$screenshot" 2>/dev/null
            else
                wayshot --output "$monitor" --stdout | ffmpeg -i - -vf "boxblur=2:1" -y "$screenshot" 2>/dev/null
            fi
        else
            wayshot --output "$monitor" --stdout | magick - -resize 50% -blur 0x2 -resize 200% "$screenshot"
        fi
        echo "Finished wayshot for $monitor at $(date '+%H:%M:%S.%3N')" >> /tmp/screenshot_timing.log
    else
        echo "Using grim for $monitor at $(date '+%H:%M:%S.%3N')" >> /tmp/screenshot_timing.log
        # Try GPU-accelerated blur first, fallback to CPU
        if command -v ffmpeg >/dev/null 2>&1; then
            # Try VAAPI (Intel/AMD), then NVENC (NVIDIA), then CPU
            if ffmpeg -hide_banner -f lavfi -i testsrc2=duration=1:size=32x32:rate=1 -vf hwupload,boxblur_vaapi=2:1,hwdownload,format=png -f null - 2>/dev/null; then
                grim -o "$monitor" - | ffmpeg -hwaccel vaapi -hwaccel_output_format vaapi -i - -vf "hwupload,boxblur_vaapi=2:1,hwdownload,format=png" -y "$screenshot" 2>/dev/null
            elif ffmpeg -hide_banner -f lavfi -i testsrc2=duration=1:size=32x32:rate=1 -vf hwupload_cuda,boxblur_cuda=2:1,hwdownload,format=png -f null - 2>/dev/null; then
                grim -o "$monitor" - | ffmpeg -hwaccel cuda -hwaccel_output_format cuda -i - -vf "hwupload_cuda,boxblur_cuda=2:1,hwdownload,format=png" -y "$screenshot" 2>/dev/null
            else
                grim -o "$monitor" - | ffmpeg -i - -vf "boxblur=2:1" -y "$screenshot" 2>/dev/null
            fi
        else
            grim -o "$monitor" - | magick - -resize 50% -blur 0x2 -resize 200% "$screenshot"
        fi
        echo "Finished grim for $monitor at $(date '+%H:%M:%S.%3N')" >> /tmp/screenshot_timing.log
    fi
}

# Process all monitors in parallel
for monitor in $MONITORS; do
    process_monitor "$monitor" &
done

# Wait for all background processes to complete
wait

# Launch hyprlock
hyprlock