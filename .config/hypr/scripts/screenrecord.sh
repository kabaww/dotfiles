#!/bin/bash

# --- Configuration ---
# Directory where recordings will be saved
VIDEOS_DIR="$HOME/Screenshots/Recordings"
# Video file extension (use .mp4 for good compatibility, or .mkv)
FILE_EXT="mp4"
# wf-recorder options (adjust as needed for quality/performance)
# Example: -c libx264rgb -x yuv420p -r 60 -f
WF_OPTS="-c libx264 -x yuv420p -r 60"

# Temporary files to store the start time and the output file path
START_TIME_FILE="/tmp/wf-recorder-start-time"
OUTPUT_FILE_FILE="/tmp/wf-recorder-output-file"

# Create the videos directory if it doesn't exist
mkdir -p "$VIDEOS_DIR"

# Check if wf-recorder is already running
if pgrep -x "wf-recorder" > /dev/null; then
    
    # --- Stop Recording ---
    
    # Send SIGINT to stop the recording gracefully (like pressing Ctrl+C)
    pkill -INT -x wf-recorder

# 1. Retrieve the saved file path
    # RECORD_FILE_PATH=$(cat "$OUTPUT_FILE_FILE" 2>/dev/null)
    #
    # # 2. Add the file path to CopyQ
    # if command -v copyq &> /dev/null && [ -n "$RECORD_FILE_PATH" ]; then
    #     # The 'add' command adds an item to CopyQ history and makes it the active clipboard content
    #     copyq copy < "$RECORD_FILE_PATH"
    #     CLIPBOARD_NOTIF_SUFFIX=" (Copied to CopyQ!)"
    # else
    #     CLIPBOARD_NOTIF_SUFFIX=" (Could not copy to CopyQ - is it running?)"
    # fi
    
    # Calculate duration
    if [ -f "$START_TIME_FILE" ]; then
        START_TIME=$(cat "$START_TIME_FILE")
        END_TIME=$(date +%s)
        DURATION_SECONDS=$((END_TIME - START_TIME))
        
        # Convert seconds to a human-readable format (HH:MM:SS)
        HOURS=$((DURATION_SECONDS / 3600))
        MINUTES=$(((DURATION_SECONDS % 3600) / 60))
        SECONDS=$((DURATION_SECONDS % 60))
        
        # Format the duration string
        DURATION_STRING=$(printf "%02d:%02d:%02d" $HOURS $MINUTES $SECONDS)
        
        # Clean up temporary files
        rm -f "$START_TIME_FILE" "$OUTPUT_FILE_FILE"
        
        NOTIF_BODY="Duration: $DURATION_STRING"
    else
        # Fallback if the start time file is missing
        NOTIF_BODY="Duration unknown."
    fi

    # Send stop notification
    notify-send "✅ Recording Stopped" "$NOTIF_BODY" -t 5000
    
    exit 0

else
    # --- Start Recording ---

    # Record the current Unix timestamp
    date +%s > "$START_TIME_FILE"
    
    # Use slurp to select the region
    REGION=$(slurp)
    
    # Check if a region was selected (slurp returns an empty string or non-zero exit on cancel)
    if [ $? -ne 0 ] || [ -z "$REGION" ]; then
        notify-send "❌ Recording Cancelled" "No region selected." -t 2000
        # Clean up the start time file if recording is cancelled
        rm -f "$START_TIME_FILE"
        exit 1
    fi

    # Generate filename with timestamp
    TIMESTAMP=$(date +%Y-%m-%d_%H-%M-%S)
    OUTPUT_FILE="$VIDEOS_DIR/screencast_${TIMESTAMP}.${FILE_EXT}"
    
    # Save the output file path (optional, but good for reference/debugging)
    echo "$OUTPUT_FILE" > "$OUTPUT_FILE_FILE"

    # Send start notification
    notify-send "🔴 Recording Started" "" -t 2000

    # Start wf-recorder in the background
    wf-recorder -g "$REGION" $WF_OPTS -f "$OUTPUT_FILE" &
    
    exit 0
fi
