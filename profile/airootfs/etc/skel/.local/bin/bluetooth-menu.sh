#!/usr/bin/env bash
# Bluetooth menu for waybar + fuzzel.
#   bluetooth-menu.sh              -> drop-down menu under the bar
#   bluetooth-menu.sh --status     -> waybar JSON (icon + class + tooltip)
#   bluetooth-menu.sh --toggle-power -> quick on/off (right click on the module)
#
# Styling follows ~/.local/bin/clipboard.sh (colors from ~/.config/hypr/theme).

set -uo pipefail

ICON=$(printf '\uf293') # Nerd Font nf-fa-bluetooth

# ---------------------------------------------------------------- theme
THEME="$HOME/.config/hypr/theme"
theme_val() {
    [ -r "$THEME" ] || return 0
    sed -n "s/^\\\$$1 = //p" "$THEME" | head -n 1
}

DARK=$(theme_val inactive_border); DARK=${DARK#0xff}; DARK=${DARK:-192338}
VIB=$(theme_val active_border);    VIB=${VIB#0xff};    VIB=${VIB:-8fb3e2}
MID=$(theme_val lock_color_1);     MID=${MID:-31487a}
LIGHT=$(theme_val lock_color_2);   LIGHT=${LIGHT:-c0cffa}

BAR_H=$(hyprctl layers -j 2>/dev/null |
    jq -r '[.. | objects | select(.namespace? == "waybar")][0].h // 34' 2>/dev/null)
BAR_H=${BAR_H:-34}

# Anchor the drop-down under the bluetooth icon.  When the module is clicked
# the cursor sits on the icon, so the cursor position is used; with --at-icon
# (the Super+B hotkey) the icon is located on a screenshot of the bar instead.
MON=$(hyprctl monitors -j 2>/dev/null | jq -r '[.[] | select(.focused)][0] | "\(.x) \(.y) \(.width) \(.scale)"' 2>/dev/null)
MON_X=${MON%% *}
MON_REST=${MON#* }
MON_Y=${MON_REST%% *}
MON_REST=${MON_REST#* }
MON_W=${MON_REST%% *}
MON_SCALE=${MON_REST##* }
MON_X=${MON_X:-0}
MON_Y=${MON_Y:-0}
MON_W=${MON_W:-1920}
MON_SCALE=${MON_SCALE:-1}

mid_color() {
    local hex
    hex=$(sed -n 's/^@define-color[[:space:]]\+mid_color[[:space:]]\+#\([0-9a-fA-F]\{6\}\).*/\1/p' \
        "$HOME/.config/waybar/global_colors.css" 2>/dev/null | head -n 1)
    printf '%s' "${hex:-4c535e}"
}

# Monitor-local x of the bluetooth icon centre: the leftmost wide block of the
# module background colour (@mid_color) in the right part of the bar is the
# bluetooth module (the network module right of it shares the background); the
# first glyph inside that block is the bluetooth icon.
icon_center_x() {
    local ppm hex out rc
    # a sleeping output (DPMS off) never produces a frame and grim would wait
    # for it forever
    [ "$(hyprctl monitors -j 2>/dev/null | jq -r '[.[] | select(.focused)][0].dpmsStatus // true' 2>/dev/null)" = "false" ] && return 1
    ppm=$(mktemp "${XDG_RUNTIME_DIR:-/tmp}/btbar.XXXXXX.ppm") || return 1
    if ! timeout 0.5 grim -g "${MON_X},${MON_Y} ${MON_W}x4" -t ppm "$ppm" 2>/dev/null; then
        rm -f "$ppm"
        return 1
    fi
    hex=$(mid_color)
    out=$(python3 - "$ppm" "$hex" "$MON_W" <<'PY'
import sys

path, hexcol, monw = sys.argv[1], sys.argv[2].lower(), int(sys.argv[3])
target = tuple(int(hexcol[i:i + 2], 16) for i in (0, 2, 4))

data = open(path, 'rb').read()
i = 0


def token():
    global i
    while i < len(data) and data[i:i + 1].isspace():
        i += 1
    if data[i:i + 1] == b'#':
        while data[i:i + 1] not in (b'\n', b''):
            i += 1
        return token()
    s = i
    while i < len(data) and not data[i:i + 1].isspace():
        i += 1
    return data[s:i]


if token() != b'P6':
    sys.exit(1)
w, h = int(token()), int(token())
int(token())  # maxval
i += 1
stride = w * 3


def row(y):
    off = i + y * stride
    return data[off:off + stride]


bg, fg = row(1), row(h // 2)


def px(buf, x):
    return tuple(buf[3 * x:3 * x + 3])


# leftmost solid run of the module background colour in the right part of the
# bar: the bluetooth module sits left of the network module, and both use the
# same background, so this finds the bluetooth block even if they touch
best = None
x = 0
while x < w:
    if px(bg, x) == target:
        s = x
        while x < w and px(bg, x) == target:
            x += 1
        if x - s >= 40 and s > w * 0.65:
            best = (s, x - 1)
            break
    else:
        x += 1

if best is None:
    sys.exit(1)

s, e = best

# the icon is the first visible group of pixels inside the module
start = None
for xx in range(s, min(e + 1, s + 40)):
    if px(fg, xx) != target and sum(px(fg, xx)) > 150:
        start = xx
        break

if start is None:
    print(s + 14)
else:
    end = start
    while end + 1 <= e and px(fg, end + 1) != target and sum(px(fg, end + 1)) > 150:
        end += 1
    print((start + end) // 2)
PY
)
    rc=$?
    rm -f "$ppm"
    [ "$rc" -ne 0 ] && return 1
    printf '%s\n' "$out"
}

ICON_CACHE="${XDG_RUNTIME_DIR:-/tmp}/bluetooth-menu-icon-x"

CURSOR=$(hyprctl cursorpos 2>/dev/null | tr -d ' ')
CUR_X=${CURSOR%%,*}

if [ "${1:-}" = "--at-icon" ]; then
    ICON_X=$(icon_center_x 2>/dev/null)
    # grim returns physical pixels, the icon position is in layout pixels
    if [ -n "${ICON_X:-}" ] && [ "$MON_SCALE" != "1" ]; then
        ICON_X=$(awk -v x="$ICON_X" -v s="$MON_SCALE" 'BEGIN { printf "%d", x / s }')
    fi
    if [ -n "${ICON_X:-}" ]; then
        printf '%s\n' "$ICON_X" > "$ICON_CACHE" 2>/dev/null
    elif [ -r "$ICON_CACHE" ]; then
        ICON_X=$(head -n 1 "$ICON_CACHE")
    fi
    if [ -n "${ICON_X:-}" ] && [ "$ICON_X" -eq "$ICON_X" ] 2>/dev/null; then
        CUR_X=$((MON_X + ICON_X))
    fi
fi

X_MARGIN=0
if [ -n "${CUR_X:-}" ] && [ "$CUR_X" -eq "$CUR_X" ] 2>/dev/null; then
    X_MARGIN=$((MON_W - (CUR_X - MON_X) - 24))
    [ "$X_MARGIN" -lt 0 ] && X_MARGIN=0
fi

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
    --lines 10
    --line-height 36
    --width 36
    --anchor top-right
    --x-margin "$X_MARGIN"
    --y-margin "$((BAR_H + 2))"
    # namespace is used by bluetooth-outside-click.sh to find the menu
    # geometry; the overlay layer keeps it above fullscreen windows
    --layer overlay
    --namespace btmenu
)

# ---------------------------------------------------------------- helpers
notify() { notify-send -a Bluetooth -t 3000 "Bluetooth" "$1" 2>/dev/null; }
refresh_bar() { pkill -RTMIN+8 waybar 2>/dev/null; }

bt_service_up() { [ "$(systemctl is-active bluetooth 2>/dev/null)" = active ]; }
powered() {
    bt_service_up || { echo no; return; }
    timeout 2 bluetoothctl show 2>/dev/null | awk -F': ' '/^[[:space:]]*Powered:/{print $2; exit}'
}
adapter_name() {
    bt_service_up || return 0
    timeout 2 bluetoothctl show 2>/dev/null | awk -F': ' '/^[[:space:]]*Name:/{print $2; exit}'
}

dev_list() { bt_service_up || return 0; timeout 2 bluetoothctl devices 2>/dev/null | sed -n 's/^Device \([0-9A-F:]\{17\}\)[[:space:]]\{1,\}\(.*\)$/\1\t\2/p'; }
connected_set() { bt_service_up || return 0; timeout 2 bluetoothctl devices Connected 2>/dev/null | sed -n 's/^Device \([0-9A-F:]\{17\}\).*/\1/p'; }
paired_set() { bt_service_up || return 0; timeout 2 bluetoothctl devices Paired 2>/dev/null | sed -n 's/^Device \([0-9A-F:]\{17\}\).*/\1/p'; }

pick() { # $1 = prompt; items on stdin; prints selected index
    # Clicking outside the menu is handled by a Hyprland bindn
    # (~/.local/bin/bluetooth-outside-click.sh), see hyprland.conf.
    fuzzel --dmenu --index --prompt "$1  " --only-match --no-run-if-empty "${FUZZEL_STYLE[@]}"
}

ITEMS=()
ACTS=()
PAYLOAD=()
add_item() { ITEMS+=("$1"); ACTS+=("$2"); PAYLOAD+=("${3:-}"); }

# ---------------------------------------------------------------- actions
do_power() {
    local want=$1
    if timeout 5 bluetoothctl power "$want" >/dev/null 2>&1; then
        [ "$want" = on ] && notify "Bluetooth включён" || notify "Bluetooth выключен"
    else
        if bt_service_up; then
            notify "Не удалось переключить адаптер"
        else
            notify "Служба Bluetooth не запущена. Запустите: sudo systemctl restart bluetooth"
        fi
    fi
    refresh_bar
}

do_scan() {
    notify "Сканирование устройств (8 с)…"
    bluetoothctl --timeout 8 scan on >/dev/null 2>&1
    refresh_bar
}

do_connect() {
    local mac=$1 name=$2
    notify "Подключение: $name…"
    if bluetoothctl --timeout 20 connect "$mac" 2>&1 | grep -q "Connection successful"; then
        notify "Подключено: $name"
    else
        notify "Не удалось подключить: $name"
    fi
    refresh_bar
}

do_disconnect() {
    local mac=$1 name=$2
    timeout 5 bluetoothctl disconnect "$mac" >/dev/null 2>&1
    notify "Отключено: $name"
    refresh_bar
}

do_pair() {
    local mac=$1 name=$2
    notify "Сопряжение: $name…"
    if bluetoothctl --timeout 20 pair "$mac" 2>&1 | grep -q "Pairing successful"; then
        timeout 3 bluetoothctl trust "$mac" >/dev/null 2>&1
        notify "Сопряжено: $name"
    else
        notify "Не удалось сопрячь: $name"
    fi
    refresh_bar
}

confirm() { # $1 = question
    local ans
    ans=$(printf 'Нет\nДа\n' | pick "$1")
    [ "${ans:-}" = "1" ]
}

# ---------------------------------------------------------------- submenu
device_menu() {
    local mac=$1 dname=$2 info connected paired trusted idx action

    while :; do
        info=$(timeout 3 bluetoothctl info "$mac" 2>/dev/null)
        connected=no; paired=no; trusted=no
        grep -q "Connected: yes" <<<"$info" && connected=yes
        grep -q "Paired: yes" <<<"$info" && paired=yes
        grep -q "Trusted: yes" <<<"$info" && trusted=yes

        ITEMS=(); ACTS=(); PAYLOAD=()
        if [ "$connected" = yes ]; then
            add_item "● Отключить" disconnect
        else
            add_item "○ Подключить" connect
        fi
        [ "$paired" = no ] && add_item "Сопрячь" pair
        if [ "$trusted" = yes ]; then
            add_item "Доверие: включено" untrust
        else
            add_item "Доверие: выключено" trust
        fi
        add_item "Удалить устройство" remove
        add_item "← Назад" back

        idx=$(printf '%s\n' "${ITEMS[@]}" | pick "$dname")
        [ -z "${idx:-}" ] && return
        action=${ACTS[$idx]}

        case $action in
            connect)    do_connect "$mac" "$dname" ;;
            disconnect) do_disconnect "$mac" "$dname" ;;
            pair)       do_pair "$mac" "$dname" ;;
            trust)      timeout 3 bluetoothctl trust "$mac" >/dev/null 2>&1; refresh_bar ;;
            untrust)    timeout 3 bluetoothctl untrust "$mac" >/dev/null 2>&1; refresh_bar ;;
            remove)
                if confirm "Удалить $dname?"; then
                    timeout 4 bluetoothctl remove "$mac" >/dev/null 2>&1
                    notify "Удалено: $dname"
                    refresh_bar
                    return
                fi
                ;;
            back) return ;;
        esac
    done
}

# ---------------------------------------------------------------- main menu
main_menu() {
    local p name conn par idx action mac dname

    while :; do
        p=$(powered); name=$(adapter_name)

        ITEMS=(); ACTS=(); PAYLOAD=()
        if ! bt_service_up; then
            add_item "  Bluetooth: служба не запущена" refresh
            add_item "Включить Bluetooth" power_on
        elif [ "$p" = yes ]; then
            add_item "  Bluetooth: включён${name:+ · $name}" refresh
            add_item "Выключить Bluetooth" power_off
            add_item "Сканировать устройства (8 с)" scan
        else
            add_item "  Bluetooth: выключен" refresh
            add_item "Включить Bluetooth" power_on
        fi

        conn=$(connected_set); par=$(paired_set)
        while IFS=$'\t' read -r mac dname; do
            [ -z "${mac:-}" ] && continue
            if grep -qx "$mac" <<<"$conn"; then
                add_item "● $dname" device "$mac"$'\t'"$dname"
            elif grep -qx "$mac" <<<"$par"; then
                add_item "○ $dname" device "$mac"$'\t'"$dname"
            else
                add_item "· $dname" device "$mac"$'\t'"$dname"
            fi
        done < <(dev_list)

        add_item "Открыть bluetoothctl в терминале" cli

        idx=$(printf '%s\n' "${ITEMS[@]}" | pick "Bluetooth")
        [ -z "${idx:-}" ] && exit 0
        action=${ACTS[$idx]}

        case $action in
            power_on)  do_power on ;;
            power_off) do_power off ;;
            scan)      do_scan ;;
            cli)       hyprctl dispatch exec "kitty -1 bluetoothctl" >/dev/null ;;
            device)
                IFS=$'\t' read -r mac dname <<<"${PAYLOAD[$idx]}"
                device_menu "$mac" "$dname"
                ;;
            refresh|*) : ;;
        esac
    done
}

# ---------------------------------------------------------------- modes
case "${1:-}" in
    --status)
        p=$(powered)
        if [ "$p" != yes ]; then
            jq -cn --arg t "$ICON" --arg c "off" \
                --arg tip "Bluetooth выключен" \
                '{text:$t,class:$c,tooltip:$tip}'
            exit 0
        fi
        conn=$(timeout 2 bluetoothctl devices Connected 2>/dev/null |
            sed -n 's/^Device \([0-9A-F:]\{17\}\)[[:space:]]\{1,\}\(.*\)$/\2/p')
        if [ -n "$conn" ]; then
            jq -cn --arg t "$ICON" --arg c "connected" \
                --arg tip "Bluetooth включён"$'\n'"Подключено:"$'\n'"$conn" \
                '{text:$t,class:$c,tooltip:$tip}'
        else
            jq -cn --arg t "$ICON" --arg c "on" \
                --arg tip "Bluetooth включён"$'\n'"Нет подключённых устройств" \
                '{text:$t,class:$c,tooltip:$tip}'
        fi
        ;;
    --toggle-power)
        if [ "$(powered)" = yes ]; then
            timeout 5 bluetoothctl power off >/dev/null 2>&1
        else
            timeout 5 bluetoothctl power on >/dev/null 2>&1
        fi
        refresh_bar
        ;;
    *)
        # pressing the hotkey again closes an already open menu
        if pgrep -f "fuzzel.*btmenu" >/dev/null 2>&1; then
            pkill -f "fuzzel.*btmenu"
            exit 0
        fi
        main_menu
        ;;
esac
