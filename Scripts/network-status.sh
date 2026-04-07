#!/bin/bash
# network-status.sh — wifi status for waybar custom/wifi
# Uses NetworkManager (nmcli)

WIFI=$(nmcli -t -f active,ssid,signal dev wifi 2>/dev/null | grep '^yes')

if [[ -z "$WIFI" ]]; then
    # Check if wifi is just disconnected vs off
    STATE=$(nmcli radio wifi)
    if [[ "$STATE" == "disabled" ]]; then
        echo '{"text": "󰤭 Off", "tooltip": "WiFi disabled", "class": "disabled"}'
    else
        echo '{"text": "󰤯 Down", "tooltip": "Not connected", "class": "disconnected"}'
    fi
    exit 0
fi

SSID=$(echo "$WIFI" | cut -d: -f2)
SIGNAL=$(echo "$WIFI" | cut -d: -f3)

# Icon based on signal strength
if   [[ $SIGNAL -ge 80 ]]; then ICON="󰤨"
elif [[ $SIGNAL -ge 60 ]]; then ICON="󰤥"
elif [[ $SIGNAL -ge 40 ]]; then ICON="󰤢"
elif [[ $SIGNAL -ge 20 ]]; then ICON="󰤟"
else                             ICON="󰤯"
fi

echo "{\"text\": \"$ICON $SSID\", \"tooltip\": \"SSID: $SSID\\nSignal: $SIGNAL%\", \"class\": \"connected\"}"
