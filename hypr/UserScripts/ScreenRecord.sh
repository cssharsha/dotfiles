#!/bin/bash
# Screen recording toggle script with audio source selection

RECORDINGS_DIR="$HOME/Videos/Recordings"
PID_FILE="/tmp/wf-recorder.pid"
AUDIO_CACHE="/tmp/wf-recorder-audio.cache"

# Ensure recordings directory exists
mkdir -p "$RECORDINGS_DIR"

# Check if recording is already running
if [ -f "$PID_FILE" ]; then
    # Stop recording
    PID=$(cat "$PID_FILE")
    if ps -p "$PID" > /dev/null 2>&1; then
        kill "$PID"
        rm "$PID_FILE"
        rm -f "$AUDIO_CACHE"
        notify-send -t 2000 "Screen Recording" "Recording stopped and saved"
    else
        # PID file exists but process doesn't - clean up
        rm "$PID_FILE"
        rm -f "$AUDIO_CACHE"
        notify-send -t 2000 "Screen Recording" "No active recording found"
    fi
else
    # Get list of audio sources with descriptions
    AUDIO_SOURCES=$(pactl list sources | awk '
        /Name:/ {name=$2}
        /Description:/ {
            desc=$0
            sub(/^[[:space:]]*Description:[[:space:]]*/, "", desc)
            if (name != "") {
                print desc " | " name
                name=""
            }
        }
    ')

    # Show rofi menu to select audio source
    SELECTED=$(echo "$AUDIO_SOURCES" | rofi -dmenu -i -p "Select Audio Source" -theme-str 'window {width: 50%;}')

    # Exit if no selection made
    if [ -z "$SELECTED" ]; then
        notify-send -t 2000 "Screen Recording" "Cancelled"
        exit 0
    fi

    # Extract the source name (after the pipe)
    AUDIO_SOURCE=$(echo "$SELECTED" | awk -F' | ' '{print $2}')

    # Save selected audio source for reference
    echo "$AUDIO_SOURCE" > "$AUDIO_CACHE"

    # Start recording with timestamp-based filename
    TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
    FILENAME="recording_${TIMESTAMP}.mp4"
    FILEPATH="$RECORDINGS_DIR/$FILENAME"

    # Get area selection
    GEOMETRY=$(slurp)

    # Exit if no area selected
    if [ -z "$GEOMETRY" ]; then
        notify-send -t 2000 "Screen Recording" "Cancelled"
        exit 0
    fi

    # Start recording in background
    wf-recorder -g "$GEOMETRY" -f "$FILEPATH" --codec=libx264 --no-dmabuf --audio="$AUDIO_SOURCE" --audio-codec=flac &

    # Save PID
    echo $! > "$PID_FILE"

    # Get description for notification
    AUDIO_DESC=$(echo "$SELECTED" | awk -F' | ' '{print $1}')
    notify-send -t 3000 "Screen Recording" "Recording started: $FILENAME\nAudio: $AUDIO_DESC"
fi
