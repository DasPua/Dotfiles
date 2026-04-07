#!/bin/bash
SAVE_DIR="$HOME/Pictures/Screenshots"
mkdir -p "$SAVE_DIR"
FILENAME="$SAVE_DIR/$(date '+%Y%m%d-%H%M%S').png"

if [ -z "$1" ]; then
    CHOICE=$(printf "Region\0icon\x1fcamera-photo\nWindow\0icon\x1fwindow\nMonitor\0icon\x1fdisplay" | rofi -no-lazy-grab -dmenu -p "" -show-icons -icon-theme "Papirus-Dark" -theme ~/.config/rofi/screenshot.rasi -no-custom)

    case "$CHOICE" in
        *"Region"*)  MODE="region" ;;
        *"Window"*)  MODE="window" ;;
        *"Monitor"*) MODE="output" ;;
        *)           exit 0 ;;
    esac
else
    MODE="$1"
fi

hyprshot -m "$MODE" --freeze --raw | \
    satty --filename - \
          --output-filename "$FILENAME" \
          --early-exit \
          --copy-command wl-copy
if [ -f "$FILENAME" ]; then
    wl-copy < "$FILENAME"
fi
