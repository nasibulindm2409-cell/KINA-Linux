#!/bin/bash
# Диспетчер задач для Hyprland
# Показывает температуру, процессы, комплектующие

# Проверить какой монитор установлен
if command -v btop &> /dev/null; then
    MONITOR="btop"
elif command -v htop &> /dev/null; then
    MONITOR="htop"
else
    # Использовать встроенный простой диспетчер
    MONITOR="$HOME/.config/hypr/scripts/simple-task-manager.sh"
fi

# Запустить в kitty с красивым оформлением
kitty --class task-manager \
      --title "Диспетчер задач" \
      -o font_size=11 \
      -o background_opacity=0.95 \
      -e $MONITOR
