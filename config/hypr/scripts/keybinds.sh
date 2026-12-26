#!/usr/bin/env bash
# List every keybind that has a description
hyprctl binds -j | jq -r '
    def mods: . as $m | [[64,"SUPER"],[4,"CTRL"],[8,"ALT"],[1,"SHIFT"]]
        | map(select((($m / .[0]) | floor) % 2 == 1) | .[1]);
    .[] | select((.description // "") != "")
    | ((.modmask | mods) + [.key | ascii_upcase] | join(" + ")) + "\t" + .description' |
awk -F '\t' '{ printf "%-32s %s\n", $1, $2 }' |
rofi -dmenu -i -p keybinds -theme-str 'window { width: 48em; } listview { lines: 16; }' >/dev/null
