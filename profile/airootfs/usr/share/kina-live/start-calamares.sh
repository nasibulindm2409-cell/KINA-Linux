#!/usr/bin/env bash

# Запускает установщик Calamares в live-сессии KINA, пишет лог в ~/kina-calamares.log
[ -d /run/archiso ] || exit 0
pgrep -x calamares >/dev/null && exit 0
LOG="$HOME/kina-calamares.log"
sleep 3
export QT_QPA_PLATFORM="wayland;xcb"
{
  echo "=== KINA calamares start $(date) ==="
  env | grep -E '^(WAYLAND_DISPLAY|XDG_|DBUS_|QT_|DISPLAY|HOME|USER)=' | sort
  echo "=== calamares -d ==="
} >"$LOG" 2>&1
sudo -E calamares -d >>"$LOG" 2>&1
rc=$?
if [ "$rc" -ne 0 ]; then
  msg="Calamares завершился с кодом $rc. Лог: $LOG   (Super+Shift+R — запустить ещё раз)"
  kitty --hold sh -c 'echo "$1"; echo; echo "--- ошибки ---"; grep -iE "error|fail|critical|cannot|could not" "$2" | tail -n 25; echo; echo "--- конец лога ---"; tail -n 25 "$2"' sh "$msg" "$LOG"

fi
