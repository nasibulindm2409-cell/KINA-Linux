#!/bin/bash
# Простой диспетчер задач для Hyprland
# Работает без дополнительных зависимостей

clear

while true; do
    clear
    echo "╔══════════════════════════════════════════════════════════════════════════╗"
    echo "║                        ДИСПЕТЧЕР ЗАДАЧ - ARCH LINUX                      ║"
    echo "╚══════════════════════════════════════════════════════════════════════════╝"
    echo ""

    # CPU информация
    echo "┌─ ПРОЦЕССОР ─────────────────────────────────────────────────────────────┐"
    CPU_MODEL=$(grep "model name" /proc/cpuinfo | head -1 | cut -d':' -f2 | xargs)
    echo "│ Модель: $CPU_MODEL"

    CPU_LOAD=$(top -bn1 | grep "Cpu(s)" | sed "s/.*, *\([0-9.]*\)%* id.*/\1/" | awk '{print 100 - $1"%"}')
    echo "│ Загрузка CPU: $CPU_LOAD"

    # Температура CPU (если доступна)
    if [ -f /sys/class/thermal/thermal_zone0/temp ]; then
        TEMP=$(cat /sys/class/thermal/thermal_zone0/temp)
        TEMP_C=$((TEMP / 1000))
        echo "│ Температура: ${TEMP_C}°C"
    fi

    # Частота CPU
    if [ -f /sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq ]; then
        FREQ=$(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq)
        FREQ_MHZ=$((FREQ / 1000))
        echo "│ Частота: ${FREQ_MHZ} MHz"
    fi
    echo "└─────────────────────────────────────────────────────────────────────────┘"
    echo ""

    # GPU информация
    echo "┌─ ВИДЕОКАРТА ────────────────────────────────────────────────────────────┐"
    GPU_NAME=$(lspci | grep -E "VGA|3D" | grep NVIDIA | cut -d':' -f3 | xargs)
    if [ ! -z "$GPU_NAME" ]; then
        echo "│ Модель: $GPU_NAME"

        # NVIDIA информация
        if command -v nvidia-smi &> /dev/null; then
            GPU_TEMP=$(nvidia-smi --query-gpu=temperature.gpu --format=csv,noheader 2>/dev/null)
            GPU_MEM=$(nvidia-smi --query-gpu=memory.used,memory.total --format=csv,noheader 2>/dev/null)
            GPU_UTIL=$(nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader 2>/dev/null)

            [ ! -z "$GPU_TEMP" ] && echo "│ Температура GPU: ${GPU_TEMP}°C"
            [ ! -z "$GPU_UTIL" ] && echo "│ Загрузка GPU: $GPU_UTIL"
            [ ! -z "$GPU_MEM" ] && echo "│ Память GPU: $GPU_MEM"
        fi
    fi
    echo "└─────────────────────────────────────────────────────────────────────────┘"
    echo ""

    # Память
    echo "┌─ ОПЕРАТИВНАЯ ПАМЯТЬ ────────────────────────────────────────────────────┐"
    MEM_INFO=$(free -h | grep Mem)
    MEM_TOTAL=$(echo $MEM_INFO | awk '{print $2}')
    MEM_USED=$(echo $MEM_INFO | awk '{print $3}')
    MEM_FREE=$(echo $MEM_INFO | awk '{print $4}')
    echo "│ Всего: $MEM_TOTAL  │  Использовано: $MEM_USED  │  Свободно: $MEM_FREE"
    echo "└─────────────────────────────────────────────────────────────────────────┘"
    echo ""

    # Топ процессов
    echo "┌─ ТОП ПРОЦЕССОВ (по CPU) ────────────────────────────────────────────────┐"
    echo "│  PID      CPU%    MEM%    КОМАНДА"
    ps aux --sort=-%cpu | head -11 | tail -10 | awk '{printf "│  %-8s %-7s %-7s %s\n", $2, $3"%", $4"%", $11}'
    echo "└─────────────────────────────────────────────────────────────────────────┘"
    echo ""

    echo "Обновление каждые 2 секунды... (Нажми Ctrl+C или 'q' для выхода)"

    # Проверка на выход
    read -t 2 -n 1 key
    if [[ $key == "q" ]]; then
        clear
        exit 0
    fi
done
