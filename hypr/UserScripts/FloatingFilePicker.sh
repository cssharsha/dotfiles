#!/bin/bash
# Floating File Picker - Opens selected file in a floating window

# Use rofi to select a file
selected_file=$(rofi -show filebrowser -modi filebrowser)

# Check if a file was selected
if [ -n "$selected_file" ]; then
    # Check if it's an image file
    mime_type=$(file --mime-type -b "$selected_file")

    if [[ "$mime_type" == image/* ]]; then
        # Open the image file with xdg-open (will float based on window rules)
        xdg-open "$selected_file"
    else
        # Show error notification for unsupported file types
        notify-send -u normal "File Not Supported" "Only image files are currently supported.\n\nSelected: $(basename "$selected_file")\nType: $mime_type"
    fi
fi
