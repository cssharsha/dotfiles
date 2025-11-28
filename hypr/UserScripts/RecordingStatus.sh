#!/bin/bash
# Waybar recording status indicator

PID_FILE="/tmp/wf-recorder.pid"
AUDIO_CACHE="/tmp/wf-recorder-audio.cache"

if [ -f "$PID_FILE" ]; then
    PID=$(cat "$PID_FILE")
    if ps -p "$PID" > /dev/null 2>&1; then
        # Recording is active

        # Get audio source info if available
        AUDIO_INFO=""
        if [ -f "$AUDIO_CACHE" ]; then
            AUDIO_SOURCE=$(cat "$AUDIO_CACHE")
            # Get short description
            AUDIO_DESC=$(pactl list sources | grep -A 10 "Name: $AUDIO_SOURCE" | grep "Description:" | sed 's/.*Description: //' | head -1)
            AUDIO_INFO="$AUDIO_DESC"
        fi

        # Calculate recording duration
        START_TIME=$(stat -c %Y "$PID_FILE")
        CURRENT_TIME=$(date +%s)
        DURATION=$((CURRENT_TIME - START_TIME))

        # Format duration as MM:SS
        MINUTES=$((DURATION / 60))
        SECONDS=$((DURATION % 60))
        TIME_STR=$(printf "%02d:%02d" $MINUTES $SECONDS)

        # Output JSON for waybar
        echo "{\"text\":\"  $TIME_STR\", \"tooltip\":\"Recording Active\\nDuration: $TIME_STR\\nAudio: $AUDIO_INFO\", \"class\":\"recording\"}"
        exit 0
    fi
fi

# No recording active
echo "{\"text\":\"\", \"tooltip\":\"No recording\", \"class\":\"idle\"}"
