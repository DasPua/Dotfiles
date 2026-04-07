#!/bin/bash
dnd=$(swaync-client -D 2>/dev/null)
count=$(swaync-client -c 2>/dev/null)

if [ "$dnd" = "true" ]; then
  echo '{"text": "", "class": "dnd", "alt": "dnd"}'
else
  if [ "$count" -gt 0 ] 2>/dev/null; then
    echo "{\"text\": \"$count\", \"class\": \"notify\", \"alt\": \"default\"}"
  else
    echo '{"text": "", "class": "none", "alt": "default"}'
  fi
fi
