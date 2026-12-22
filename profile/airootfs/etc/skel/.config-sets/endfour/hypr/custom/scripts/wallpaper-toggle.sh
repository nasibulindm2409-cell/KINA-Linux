#!/usr/bin/env bash
# Cycle wallpaper through violet.jpg -> Arctic.jpg -> Horison.jpg -> forest.jpg -> violet.jpg.
# Quickshell renders the wallpaper from background.wallpaperPath in the
# illogical-impulse config, so changing that value updates it live.
set -euo pipefail

CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/illogical-impulse/config.json"
WALL_DIR="$HOME/Themes_wall"
VIOLET="$WALL_DIR/violet.jpg"
ARCTIC="$WALL_DIR/Arctic.jpg"
HORISON="$WALL_DIR/Horison.jpg"
FOREST="$WALL_DIR/forest.jpg"

if [[ ! -f "$CONFIG" ]]; then
    echo "Config not found: $CONFIG" >&2
    exit 1
fi

current="$(jq -r '.background.wallpaperPath // ""' "$CONFIG" 2>/dev/null || true)"

case "$current" in
    "$VIOLET")  target="$ARCTIC" ;;
    "$ARCTIC")  target="$HORISON" ;;
    "$HORISON") target="$FOREST" ;;
    "$FOREST")  target="$VIOLET" ;;
    *)          target="$VIOLET" ;;
esac

if [[ ! -f "$target" ]]; then
    echo "Wallpaper not found: $target" >&2
    exit 1
fi

tmp="$(mktemp "${CONFIG}.XXXXXX")"
jq --arg path "$target" '.background.wallpaperPath = $path' "$CONFIG" > "$tmp"
mv "$tmp" "$CONFIG"

notify-send -a "Wallpaper" -i "$target" "Wallpaper" "$(basename "$target" .jpg)" 2>/dev/null || true
