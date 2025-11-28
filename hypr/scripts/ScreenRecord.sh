#!/bin/bash
# Screen recording script with area selection
# Supports full screen and area selection

# Variables
time=$(date "+%d-%b_%H-%M-%S")
dir="$(xdg-user-dir VIDEOS)/Recordings"
file="Recording_${time}.mp4"
pidfile="/tmp/screen-record.pid"

iDIR="$HOME/.config/swaync/icons"
iDoR="$HOME/.config/swaync/images"
sDIR="$HOME/.config/hypr/scripts"

# Notification commands
notify_cmd="notify-send -h string:x-canonical-private-synchronous:record-notify"

# Create directory if it doesn't exist
if [[ ! -d "$dir" ]]; then
    mkdir -p "$dir"
fi

# Check if recording is already running
is_recording() {
    if [[ -f "$pidfile" ]]; then
        pid=$(cat "$pidfile")
        if ps -p "$pid" > /dev/null 2>&1; then
            return 0
        else
            rm "$pidfile"
            return 1
        fi
    fi
    return 1
}

# Stop recording
stop_recording() {
    if is_recording; then
        pid=$(cat "$pidfile")
        kill -INT "$pid" 2>/dev/null
        rm "$pidfile"

        if [[ -n "$sDIR" ]] && [[ -f "$sDIR/Sounds.sh" ]]; then
            "$sDIR/Sounds.sh" --screenshot
        fi

        sleep 1
        latest_file=$(ls -t "$dir"/*.mp4 2>/dev/null | head -n1)
        if [[ -f "$latest_file" ]]; then
            resp=$(timeout 10 $notify_cmd -A action1=Open -A action2=Delete -i "$iDIR/picture.png" " Recording Stopped" " Saved to: $(basename "$latest_file")")
            case "$resp" in
                action1)
                    xdg-open "$latest_file" &
                    ;;
                action2)
                    rm "$latest_file" &
                    $notify_cmd -i "$iDoR/note.png" " Deleted" " Recording file deleted"
                    ;;
            esac
        else
            $notify_cmd -i "$iDoR/note.png" " Recording Stopped" " File saved in $dir"
        fi
    else
        $notify_cmd -i "$iDoR/note.png" " Not Recording" " No active recording found"
    fi
}

# Record full screen
record_fullscreen() {
    if is_recording; then
        $notify_cmd -i "$iDoR/note.png" " Already Recording" " Stop current recording first"
        return 1
    fi

    $notify_cmd -i "$iDIR/record.png" " Recording Started" " Full screen recording..."

    if [[ -n "$sDIR" ]] && [[ -f "$sDIR/Sounds.sh" ]]; then
        "$sDIR/Sounds.sh" --screenshot
    fi

    # Using wf-recorder (preferred for Wayland) with software encoding
    if command -v wf-recorder &> /dev/null; then
        wf-recorder -f "$dir/$file" --codec=libx264 --no-dmabuf &
        echo $! > "$pidfile"
    # Fallback to ffmpeg with x11grab (if XWayland)
    elif command -v ffmpeg &> /dev/null; then
        ffmpeg -f x11grab -framerate 30 -video_size $(xdpyinfo | awk '/dimensions/{print $2}') \
            -i :0.0 -c:v libx264 -preset ultrafast -crf 23 "$dir/$file" &
        echo $! > "$pidfile"
    else
        $notify_cmd -i "$iDoR/error.png" " Error" " Neither wf-recorder nor ffmpeg found"
        return 1
    fi
}

# Record selected area
record_area() {
    if is_recording; then
        $notify_cmd -i "$iDoR/note.png" " Already Recording" " Stop current recording first"
        return 1
    fi

    # Get area selection using slurp
    geometry=$(slurp 2>/dev/null)

    if [[ -z "$geometry" ]]; then
        $notify_cmd -i "$iDoR/note.png" " Cancelled" " No area selected"
        return 1
    fi

    $notify_cmd -i "$iDIR/record.png" " Recording Started" " Recording selected area..."

    if [[ -n "$sDIR" ]] && [[ -f "$sDIR/Sounds.sh" ]]; then
        "$sDIR/Sounds.sh" --screenshot
    fi

    # Using wf-recorder with geometry and software encoding
    if command -v wf-recorder &> /dev/null; then
        wf-recorder -g "$geometry" -f "$dir/$file" --codec=libx264 --no-dmabuf &
        echo $! > "$pidfile"
    else
        $notify_cmd -i "$iDoR/error.png" " Error" " wf-recorder not found. Install it for area recording."
        return 1
    fi
}

# Record with audio
record_area_audio() {
    if is_recording; then
        $notify_cmd -i "$iDoR/note.png" " Already Recording" " Stop current recording first"
        return 1
    fi

    # Get area selection using slurp
    geometry=$(slurp 2>/dev/null)

    if [[ -z "$geometry" ]]; then
        $notify_cmd -i "$iDoR/note.png" " Cancelled" " No area selected"
        return 1
    fi

    $notify_cmd -i "$iDIR/record.png" " Recording Started" " Recording with audio..."

    if [[ -n "$sDIR" ]] && [[ -f "$sDIR/Sounds.sh" ]]; then
        "$sDIR/Sounds.sh" --screenshot
    fi

    # Using wf-recorder with geometry, audio, and software encoding
    if command -v wf-recorder &> /dev/null; then
        wf-recorder -g "$geometry" -f "$dir/$file" --audio --codec=libx264 --no-dmabuf &
        echo $! > "$pidfile"
    else
        $notify_cmd -i "$iDoR/error.png" " Error" " wf-recorder not found"
        return 1
    fi
}

# Show help
show_help() {
    echo "Screen Recording Script"
    echo "Usage: $0 [option]"
    echo ""
    echo "Options:"
    echo "  --fullscreen    Record entire screen"
    echo "  --area          Record selected area"
    echo "  --area-audio    Record selected area with audio"
    echo "  --stop          Stop current recording"
    echo "  --toggle-area   Toggle recording (start area or stop)"
    echo ""
    echo "Recording location: $dir"
}

# Main logic
case "$1" in
    --fullscreen)
        record_fullscreen
        ;;
    --area)
        record_area
        ;;
    --area-audio)
        record_area_audio
        ;;
    --stop)
        stop_recording
        ;;
    --toggle-area)
        if is_recording; then
            stop_recording
        else
            record_area
        fi
        ;;
    --help|-h)
        show_help
        ;;
    *)
        echo "Invalid option. Use --help for usage information"
        show_help
        exit 1
        ;;
esac

exit 0
