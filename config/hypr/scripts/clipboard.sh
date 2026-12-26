#!/usr/bin/env bash
# Clipboard history: Enter copies, Alt+d deletes the entry, Alt+w wipes everything
sel=$(cliphist list | rofi -dmenu -i -p clipboard -display-columns 2 \
    -kb-custom-1 "Alt+d" -kb-custom-2 "Alt+w" -mesg "Enter copy   Alt+d delete   Alt+w wipe")
case $? in
    0)  [ -n "$sel" ] && cliphist decode <<<"$sel" | wl-copy ;;
    10) cliphist delete <<<"$sel" ;;
    11) cliphist wipe ;;
esac
