#!/bin/bash

# Install the Obsidian Moss desktop extras: the bar and glass drawers,
# notifications, dock, menu, OSD, and window look. Everything it replaces is
# backed up first; uninstall.sh puts it back.

set -euo pipefail

EXTRAS=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
CONFIG="$HOME/.config"
BACKUP="$CONFIG/omarchy/obsidian-moss-backup"
SHELL_JSON="$CONFIG/omarchy/shell.json"
HYPR="$CONFIG/hypr/hyprland.lua"

for cmd in omarchy jq; do
  command -v "$cmd" >/dev/null || { echo "$cmd not found. These extras need Omarchy 4.6 or newer." >&2; exit 1; }
done
[[ -f $HYPR ]] || { echo "$HYPR not found. These extras need Omarchy 4.6 or newer." >&2; exit 1; }

if [[ ${1:-} != "--yes" ]]; then
  echo "This switches your bar layout, adds the anik.* shell plugins, and loads one"
  echo "extra Hyprland file. Your current files are backed up to:"
  echo "  $BACKUP"
  read -rp "Continue? [y/N] " answer
  [[ $answer == [yY]* ]] || exit 0
fi

# Only the first install fills the backup, so running this again to update
# never overwrites your original files with ours.
first=0
[[ -d $BACKUP ]] || first=1
mkdir -p "$BACKUP" "$CONFIG/omarchy/plugins" "$HOME/.local/bin"
backup() {
  (( first )) && [[ -e $1 ]] || return 0
  mkdir -p "$BACKUP/$(dirname "${1#"$HOME"/}")"
  cp -a "$1" "$BACKUP/${1#"$HOME"/}"
}

echo "Installing shell plugins..."
for plugin in "$EXTRAS"/plugins/anik.*; do
  target="$CONFIG/omarchy/plugins/$(basename "$plugin")"
  backup "$target"
  rm -rf "$target"
  cp -a "$plugin" "$target"
done

backup "$HOME/.local/bin/anik-screenrecord-pause"
install -m755 "$EXTRAS/bin/anik-screenrecord-pause" "$HOME/.local/bin/anik-screenrecord-pause"

echo "Installing window look..."
backup "$HYPR"
backup "$CONFIG/hypr/obsidian_moss.lua"
cp "$EXTRAS/hypr/obsidian_moss.lua" "$CONFIG/hypr/obsidian_moss.lua"
grep -qF 'require("hypr.obsidian_moss")' "$HYPR" ||
  printf '\n-- Obsidian Moss desktop extras\nrequire("hypr.obsidian_moss")\n' >>"$HYPR"

echo "Installing bar layout..."
backup "$SHELL_JSON"
[[ -s $SHELL_JSON ]] || cp "${OMARCHY_PATH:-/usr/share/omarchy}/config/omarchy/shell.json" "$SHELL_JSON"
# Takes over the bar and adds our plugins; your dock pins, idle times and
# other plugins stay as they are.
new=$(mktemp)
jq --slurpfile moss "$EXTRAS/shell.json" '
  $moss[0] as $m
  | .bar = $m.bar
  | .plugins = ((.plugins // []) + $m.plugins | unique_by(.id))
  | .disabledPlugins = ((.disabledPlugins // []) + $m.disabledPlugins | unique)
  | .cloneSourceRestores = ((.cloneSourceRestores // []) + $m.cloneSourceRestores | unique)
' "$SHELL_JSON" >"$new"
cat "$new" >"$SHELL_JSON"
rm -f "$new"

hyprctl reload >/dev/null 2>&1 || true
omarchy restart shell

echo
echo "Done. To undo: $EXTRAS/uninstall.sh"
