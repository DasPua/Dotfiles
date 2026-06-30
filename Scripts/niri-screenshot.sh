#!/usr/bin/env bash

set -o errexit
set -o pipefail
set -o nounset

SAVE_DIR="${HOME}/Pictures/Screenshots"
mkdir -p "${SAVE_DIR}"

FILENAME="${SAVE_DIR}/$(date '+%Y%m%d-%H%M%S').png"

if [ -z "${1:-}" ]; then
    CHOICE=$(printf "Region\nWindow\nMonitor (Focused)\nMonitor (All)" | \
        rofi -dmenu \
             -p "Screenshot" \
             -theme ~/.config/rofi/screenshot.rasi)

    case "${CHOICE}" in
        "Region")            MODE="region" ;;
        "Window")            MODE="window" ;;
        "Monitor (Focused)") MODE="monitor-focused" ;;
        "Monitor (All)")     MODE="monitor-all" ;;
        *) exit 0 ;;
    esac
else
    MODE="$1"
fi

take_and_annotate() {
    satty --filename - \
          --output-filename "${FILENAME}" \
          --early-exit

    if [ -f "${FILENAME}" ]; then
        wl-copy --type image/png < "${FILENAME}"
    fi
}

case "${MODE}" in
    region)
        GEOM=$(slurp -d)
        [ -z "${GEOM}" ] && exit 0

        grim -g "${GEOM}" - | take_and_annotate
        ;;

    window)
        niri msg action screenshot-window

        sleep 0.5

        wl-paste --type image/png | take_and_annotate
        ;;

    monitor-focused)
        grim -o "$(niri msg --json focused-output | jq -r .name)" - | \
            take_and_annotate
        ;;

    monitor-all)
        grim - | take_and_annotate
        ;;

    *)
        echo "'${MODE}' is not supported!"
        exit 1
        ;;
esac
