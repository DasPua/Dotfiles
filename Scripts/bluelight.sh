#!/bin/bash
# bluelight.sh — toggle hyprsunset blue light filter on/off

TEMP=3500  # Kelvin when enabled — adjust to taste

if pgrep -x hyprsunset > /dev/null; then
    pkill hyprsunset
else
    hyprsunset -t $TEMP &
fi
