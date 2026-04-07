#!/bin/bash
sleep 0.5

# Read wallpaper path from waypaper config
CURRENT_WALLPAPER=$(grep '^wallpaper' ~/.config/waypaper/config.ini | cut -d'=' -f2 | xargs | sed "s|~|$HOME|")

if [ -z "$CURRENT_WALLPAPER" ] || [ ! -f "$CURRENT_WALLPAPER" ]; then
    echo "Error: Could not determine active wallpaper"
    echo "Got: $CURRENT_WALLPAPER"
    exit 1
fi

echo "Pywal: Generating theme from $CURRENT_WALLPAPER"

# --- PYWAL ---
wal -i "$CURRENT_WALLPAPER" -n -s

# --- WAYBAR (clean restart) ---
pkill waybar
sleep 0.2
waybar &

# --- SWAYNC ---
swaync-client -rs

echo "Theme updated"
