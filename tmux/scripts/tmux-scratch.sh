#!/usr/bin/env bash

# Tmux Scratchpad Toggle Script
# Creates a floating popup window that acts as a scratchpad

SCRATCH_SESSION="scratch"

# Check if the scratch session exists
if tmux has-session -t="$SCRATCH_SESSION" 2>/dev/null; then
    # Session exists, toggle it
    if [ "$(tmux display-message -p '#S')" = "$SCRATCH_SESSION" ]; then
        # We're in the scratch session, detach
        tmux detach-client
    else
        # Attach to scratch session in a popup
        tmux display-popup -E -w 80% -h 80% "tmux attach-session -t $SCRATCH_SESSION"
    fi
else
    # Create new scratch session in a popup
    tmux display-popup -E -w 80% -h 80% "tmux new-session -s $SCRATCH_SESSION"
fi
