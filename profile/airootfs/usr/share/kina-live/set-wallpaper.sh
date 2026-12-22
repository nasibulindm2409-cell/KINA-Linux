#!/usr/bin/env bash
# KINA live: ждёт awww-daemon и ставит обои, лог в ~/kina-wallpaper.log
LOG="$HOME/kina-wallpaper.log"
ns=wayland-1
wp="$1"
{
  echo "=== $(date) wp=$wp WAYLAND_DISPLAY=$WAYLAND_DISPLAY XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR"
  [ -f "$wp" ] || wp="$(ls "$HOME"/Themes_wall/* 2>/dev/null | head -n1)"

  echo "using: $wp"
  pgrep -x awww-daemon >/dev/null || { echo "daemon not running, starting"; awww-daemon --namespace "$ns" >/dev/null 2>&1 & }
  for i in $(seq 1 30); do
    awww query --namespace "$ns" >/dev/null 2>&1 && { echo "daemon ready after $i tries"; break; }
    sleep 0.5
  done
  for i in 1 2 3 4 5; do
    if awww img --namespace "$ns" "$wp"; then echo "OK"; exit 0; fi
    echo "img failed, attempt $i"; sleep 1
  done
  echo "FAILED"
} >>"$LOG" 2>&1
