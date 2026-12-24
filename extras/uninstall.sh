#!/bin/bash

# Put back everything install.sh replaced, and remove what it added.

set -euo pipefail

EXTRAS=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
CONFIG="$HOME/.config"
BACKUP="$CONFIG/omarchy/obsidian-moss-backup"

[[ -d $BACKUP ]] || { echo "No backup at $BACKUP, so there is nothing to undo." >&2; exit 1; }

if [[ ${1:-} != "--yes" ]]; then
  echo "This restores your files from $BACKUP."
  echo "Changes made since the install to shell.json and hyprland.lua are lost."
  read -rp "Continue? [y/N] " answer
  [[ $answer == [yY]* ]] || exit 0
fi

restore() {
  local saved="$BACKUP/${1#"$HOME"/}"
  rm -rf "$1"
  if [[ -e $saved ]]; then cp -a "$saved" "$1"; fi
}

restore "$CONFIG/omarchy/shell.json"
restore "$CONFIG/hypr/hyprland.lua"
restore "$CONFIG/hypr/obsidian_moss.lua"
restore "$HOME/.local/bin/anik-screenrecord-pause"
for plugin in "$EXTRAS"/plugins/anik.*; do
  restore "$CONFIG/omarchy/plugins/$(basename "$plugin")"
done
mv "$BACKUP" "$BACKUP-restored-$(date +%Y%m%d-%H%M%S)"

hyprctl reload >/dev/null 2>&1 || true
omarchy restart shell
echo "Done. Your previous setup is back."
