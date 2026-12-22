#!/usr/bin/env bash
# Close the bluetooth fuzzel menu when the left mouse button is clicked
# outside of it.  Called by a non-consuming Hyprland bind (bindn), so the
# click itself still reaches whatever is under the cursor.
#
# The menu runs on the layer-shell with the namespace "btmenu"; its geometry
# is taken from `hyprctl layers`, the click position from the cursor.

set -uo pipefail

PATTERN='fuzzel.*btmenu'

# fast path: menu is not open -> nothing to do
pgrep -f "$PATTERN" >/dev/null 2>&1 || exit 0

read -r cx cy < <(hyprctl cursorpos 2>/dev/null | tr -d ',')
[ -z "${cx:-}" ] && exit 0

read -r mx my mw mh < <(
    hyprctl layers -j 2>/dev/null |
        jq -r '[.. | objects | select(.namespace? == "btmenu")][0] | "\(.x) \(.y) \(.w) \(.h)"' 2>/dev/null
)
[ -z "${mw:-}" ] && exit 0

if [ "$cx" -lt "$mx" ] || [ "$cx" -ge "$((mx + mw))" ] ||
   [ "$cy" -lt "$my" ] || [ "$cy" -ge "$((my + mh))" ]; then
    pkill -f "$PATTERN"
fi

exit 0
