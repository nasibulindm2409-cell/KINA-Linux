#!/usr/bin/env bash
# KINA: тёмная тема Illogical Impulse при первом запуске
f="$HOME/.local/state/kina/ii-dark-done"
[ -e "$f" ] && exit 0
gsettings set org.gnome.desktop.interface color-scheme prefer-dark
sleep 4
"$HOME/.config/quickshell/ii/scripts/colors/switchwall.sh" --mode dark --noswitch \
  && { mkdir -p "$(dirname "$f")"; touch "$f"; }
