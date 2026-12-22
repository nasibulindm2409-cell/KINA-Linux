[ -f "$HOME/.cache/kina-paths-fixed" ] || { grep -rIl "/home/dmitriy" "$HOME/.config" "$HOME/.config-sets" "$HOME/.local/bin" 2>/dev/null | xargs -r sed -i "s#/home/dmitriy#$HOME#g"; mkdir -p "$HOME/.cache"; touch "$HOME/.cache/kina-paths-fixed"; }
export PATH="$HOME/.local/bin:$PATH"

if [ "$(tty)" = /dev/tty1 ] && [ -z "$DISPLAY" ] && [ -z "$WAYLAND_DISPLAY" ]; then
  if [ -d /run/archiso ]; then
    # live-ISO: отдельная сессия (waybar + обои + Calamares); при сбое остаёмся в консоли
    bash /usr/local/bin/kina-live-session
    echo "KINA live: графическая сессия завершилась. Повтор: kina-live-session | обычная сессия: session-run"
  else
    exec session-run
  fi
fi
