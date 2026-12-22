#!/bin/sh
dir=~/Pictures/Screenshots
mkdir -p "$dir"
f="$dir/$(date +%F_%H-%M-%S).png"
case "$1" in
  clipfull) maim | xclip -selection clipboard -t image/png && notify-send "Скриншот в буфере обмена" ;;
  full) maim "$f" && notify-send "Скриншот сохранён" "$f" ;;
  area) maim -s "$f" && notify-send "Скриншот сохранён" "$f" ;;
  clip) maim -s | xclip -selection clipboard -t image/png && notify-send "Область в буфере обмена" ;;
esac
