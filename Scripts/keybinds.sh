#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────────────
#  keybinds-rofi.sh  —  Preview Neovim & tmux keybinds via Rofi
# ─────────────────────────────────────────────────────────────────────────────

NVIM_KEYMAPS="$HOME/.config/nvim/lua/config/keymaps.lua"
TMUX_CONF="$HOME/.config/tmux/tmux.conf"

# ── Parse Neovim keymaps from keymaps.lua ────────────────────────────────────
parse_nvim() {
  awk '
    /vim\.keymap\.set\(/ {
      line = $0
      while (line !~ /\)$/ && line !~ /\},\s*\{/ ) {
        if ((getline next_line) <= 0) break
        line = line " " next_line
      }

      key = ""
      if (match(line, /keymap\.set\([^,]+,\s*"([^"]+)"/, m)) key = m[1]
      else if (match(line, /keymap\.set\([^,]+,\s*'"'"'([^'"'"']+)'"'"'/, m)) key = m[1]

      desc = ""
      if (match(line, /desc\s*=\s*"([^"]+)"/, m)) desc = m[1]
      else if (match(line, /desc\s*=\s*'"'"'([^'"'"']+)'"'"'/, m)) desc = m[1]

      if (key != "" && desc != "") {
        printf "neovim  :  %-22s  :  %s\n", key, desc
      }
    }

    /set_keymap\(/ {
      line = $0
      key = ""; desc = ""

      n = split(line, parts, /,/)
      if (n >= 4) {
        gsub(/\s*"/, "", parts[2]); gsub(/".*/, "", parts[2]); key = parts[2]
        for (i = n; i >= 1; i--) {
          if (match(parts[i], /"([^"]+)"/, m)) { desc = m[1]; break }
        }
      }

      if (key != "" && desc != "" && key !~ /^<cmd>/) {
        printf "neovim  :  %-22s  :  %s\n", key, desc
      }
    }
  ' "$NVIM_KEYMAPS" 2>/dev/null | sort -k3
}

# ── Parse tmux binds from tmux.conf ──────────────────────────────────────────
parse_tmux() {
  awk '
    /^bind(-key)?\s/ {
      sub(/^bind-key\s+/, "")
      sub(/^bind\s+/, "")

      no_prefix = 0
      note = ""
      while ($1 == "-n" || $1 == "-r" || $1 == "-T") {
        if ($1 == "-n") { no_prefix = 1; $1="" }
        else if ($1 == "-r") { note = " [repeatable]"; $1="" }
        else if ($1 == "-T") { $1=""; $1="" }
        sub(/^\s+/, "")
      }

      key = $1
      $1 = ""
      sub(/^\s+/, "")
      cmd = $0
      sub(/\s*#.*$/, "", cmd)
      gsub(/\s+/, " ", cmd)

      if (key == "" || cmd == "") next

      bind = no_prefix ? key : "C-a + " key
      printf "tmux    :  %-22s  :  %s%s\n", bind, cmd, note
    }

    /^bind-key\s+-T\s+copy-mode-vi/ {
      match($0, /-T copy-mode-vi\s+(\S+)\s+(.+)/, m)
      if (m[1] != "") {
        printf "tmux    :  %-22s  :  %s\n", "[vi-copy] " m[1], m[2]
      }
    }
  ' "$TMUX_CONF" 2>/dev/null
}

# ── Build the full list ───────────────────────────────────────────────────────
build_list() {
  parse_nvim
  parse_tmux
}

# ── Launch Rofi ───────────────────────────────────────────────────────────────
SELECTION=$(build_list | rofi \
  -dmenu \
  -i \
  -p " Keybinds" \
  -config ~/.config/rofi/keybinds.rasi \
  -format s)

[ -n "$SELECTION" ] && echo "$SELECTION"
