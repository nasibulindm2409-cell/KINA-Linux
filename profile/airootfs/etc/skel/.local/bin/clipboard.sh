#!/bin/bash
# Clipboard history picker: cliphist + fuzzel (bound to Super+V).
# - narrow drop-down anchored under the waybar
# - text entries, image entries with thumbnails
# - colors follow ~/.config/hypr/theme

set -uo pipefail

# Toggle: pressing the shortcut again closes the open picker
if pgrep -f "fuzzel .*--prompt Clipboard" >/dev/null 2>&1; then
    pkill -f "fuzzel .*--prompt Clipboard"
    exit 0
fi

THEME="$HOME/.config/hypr/theme"
THUMB_DIR="$HOME/.cache/cliphist-thumbs"
mkdir -p "$THUMB_DIR"

theme_val() {
    [ -r "$THEME" ] || return 0
    sed -n "s/^\\\$$1 = //p" "$THEME" | head -n 1
}

DARK=$(theme_val inactive_border)
DARK=${DARK#0xff}
VIB=$(theme_val active_border)
VIB=${VIB#0xff}
MID=$(theme_val lock_color_1)
LIGHT=$(theme_val lock_color_2)

DARK=${DARK:-192338}
VIB=${VIB:-8fb3e2}
MID=${MID:-31487a}
LIGHT=${LIGHT:-c0cffa}

# Height of the top bar, so the picker drops down right below it
BAR_H=$(hyprctl layers -j 2>/dev/null |
    jq -r '[.. | objects | select(.namespace? == "waybar")][0].h // 34' 2>/dev/null)
BAR_H=${BAR_H:-34}

FUZZEL_STYLE=(
    --background-color "${DARK}e6"
    --text-color "${LIGHT}ff"
    --selection-color "${MID}ff"
    --selection-text-color "${LIGHT}ff"
    --match-color "${VIB}ff"
    --prompt-color "${VIB}ff"
    --input-color "${LIGHT}ff"
    --border-color "${VIB}ff"
    --border-width 2
    --border-radius 10
    --lines 8
    --line-height 40
    --width 38
    --anchor top
    --y-margin "$((BAR_H + 2))"
)

list=$(cliphist list)

if [ -z "$list" ]; then
    fuzzel --prompt-only "Clipboard is empty" "${FUZZEL_STYLE[@]}" --lines 0
    exit 0
fi

mapfile -t entries <<<"$list"

is_image() { [[ "$1" == "[[ binary data"* ]]; }

make_thumb() {
    local id=$1
    local out="$THUMB_DIR/$id.png"
    local tmp
    [ -s "$out" ] && return 0
    tmp=$(mktemp --suffix=.clipimg)
    if cliphist decode "$id" >"$tmp" 2>/dev/null; then
        magick "$tmp" -thumbnail 200x200 "$out" 2>/dev/null || cp -f "$tmp" "$out"
    fi
    rm -f "$tmp"
}
export -f make_thumb
export THUMB_DIR

# Build missing thumbnails in parallel (only for image entries)
missing=()
for line in "${entries[@]}"; do
    id=${line%%$'\t'*}
    preview=${line#*$'\t'}
    if is_image "$preview" && [ ! -s "$THUMB_DIR/$id.png" ]; then
        missing+=("$id")
    fi
done
if ((${#missing[@]})); then
    printf '%s\n' "${missing[@]}" |
        xargs -r -P 8 -I{} bash -c 'make_thumb "$@"' _ {}
fi

# Menu: index maps 1:1 to $entries, images get an icon escape
idx=$(
    for line in "${entries[@]}"; do
        id=${line%%$'\t'*}
        preview=${line#*$'\t'}
        if is_image "$preview"; then
            label=${preview/\[\[ binary data /Image  }
            label=${label% \]\]}
            if [ -s "$THUMB_DIR/$id.png" ]; then
                printf '%s\0icon\x1f%s\n' "$label" "$THUMB_DIR/$id.png"
            else
                printf '%s\n' "$label"
            fi
        else
            printf '%s\n' "$preview"
        fi
    done | fuzzel --dmenu --index --prompt "Clipboard  " \
        --only-match --no-run-if-empty "${FUZZEL_STYLE[@]}"
)
[ -z "${idx:-}" ] && exit 0

line=${entries[$idx]}
id=${line%%$'\t'*}
preview=${line#*$'\t'}

if is_image "$preview"; then
    tmp=$(mktemp)
    trap 'rm -f "$tmp"' EXIT
    cliphist decode "$id" >"$tmp" || exit 1
    mime=$(file --mime-type -b "$tmp")
    wl-copy --type "$mime" <"$tmp"
else
    cliphist decode "$id" | wl-copy
fi
