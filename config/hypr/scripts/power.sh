#!/usr/bin/env bash
# power.sh [lock|suspend|logout|reboot|shutdown]   no argument: menu
case ${1:-$(printf '%s\n' lock suspend logout reboot shutdown | rofi -dmenu -i -p power -l 5)} in
    lock)     pidof hyprlock >/dev/null || hyprlock ;;
    suspend)  systemctl suspend ;;
    logout)   hyprctl dispatch 'hl.dsp.exit()' ;;
    reboot)   systemctl reboot ;;
    shutdown) systemctl poweroff ;;
esac
