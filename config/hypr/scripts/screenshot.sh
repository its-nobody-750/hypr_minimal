#!/usr/bin/env bash
# screenshot.sh [area|screen|delayed]   no argument: menu
# Saved to ~/Pictures and copied to the clipboard.
mode=${1:-$(printf '%s\n' area screen delayed | rofi -dmenu -i -p screenshot -l 3)}

dir="$HOME/Pictures"
file="$dir/screenshot_$(date +%Y%m%d_%H%M%S).png"
mkdir -p "$dir"

focused_monitor() { hyprctl monitors -j | jq -r '.[] | select(.focused) | .name'; }

case $mode in
    area)
        hyprpicker -r -z &          # freeze the screen while selecting
        picker=$!
        trap 'kill $picker 2>/dev/null' EXIT
        sleep 0.2
        region=$(slurp -b '#00000080' -c '#e4e4e4ff' -w 1) || exit 0
        kill $picker; wait $picker 2>/dev/null; sleep 0.1
        grim -g "$region" "$file"
        ;;
    screen)  sleep 0.2; grim -o "$(focused_monitor)" "$file" ;;
    delayed) sleep 5; grim -o "$(focused_monitor)" "$file" ;;
    *) exit 0 ;;
esac || { notify-send "Screenshot failed"; exit 1; }

wl-copy --type image/png < "$file"
notify-send -i "$file" "Screenshot saved" "$file"
