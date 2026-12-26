#!/usr/bin/env bash
# Backend for the swaync panel. swaync mangles shell syntax in its config,
# so config.json only calls this script with plain arguments.
#
#   panel.sh <wifi|bluetooth|speaker|mic|awake|lid|night> status|set|toggle
#   panel.sh brightness get|set <percent>
#   panel.sh run <screenshot|picker|keybinds|wallpaper|power>
here=$(dirname "$(readlink -f "$0")")
run="${XDG_RUNTIME_DIR:-/tmp}"
item=$1 action=$2

# systemd inhibitor locks: released when turned off or on logout
inhibit_status() { [ -f "$run/inhibit-$1.pid" ] && grep -qs systemd-inhibit "/proc/$(<"$run/inhibit-$1.pid")/cmdline"; }
inhibit_on() {
    inhibit_status "$1" && return
    setsid systemd-inhibit --what="$2" --who="$1" --why="Panel toggle" --mode=block sleep infinity >/dev/null 2>&1 &
    echo $! > "$run/inhibit-$1.pid"
}
inhibit_off() {
    inhibit_status "$1" && pkill -P "$(<"$run/inhibit-$1.pid")"
    rm -f "$run/inhibit-$1.pid"
}

is_on() {
    case $item in
        wifi)      [ "$(nmcli radio wifi 2>/dev/null)" = enabled ] ;;
        bluetooth) timeout 2 bluetoothctl show 2>/dev/null | grep -q 'Powered: yes' ;;
        speaker)   wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null | grep -qv MUTED ;;
        mic)       wpctl get-volume @DEFAULT_AUDIO_SOURCE@ 2>/dev/null | grep -qv MUTED ;;
        awake|lid) inhibit_status "$item" ;;
        night)     pgrep -x hyprsunset >/dev/null ;;
    esac
}

turn() {
    case $item:$1 in
        wifi:*)        nmcli radio wifi "$1" ;;
        bluetooth:on)  rfkill unblock bluetooth; bluetoothctl power on ;;
        bluetooth:off) bluetoothctl power off ;;
        speaker:on)    wpctl set-mute @DEFAULT_AUDIO_SINK@ 0 ;;
        speaker:off)   wpctl set-mute @DEFAULT_AUDIO_SINK@ 1 ;;
        mic:on)        wpctl set-mute @DEFAULT_AUDIO_SOURCE@ 0 ;;
        mic:off)       wpctl set-mute @DEFAULT_AUDIO_SOURCE@ 1 ;;
        awake:on)      inhibit_on awake idle:sleep:handle-lid-switch ;;
        lid:on)        inhibit_on lid sleep:handle-lid-switch ;;
        awake:off|lid:off) inhibit_off "$item" ;;
        night:on)      pgrep -x hyprsunset >/dev/null || setsid -f hyprsunset -t 4500 ;;
        night:off)     pkill -x hyprsunset ;;
    esac >/dev/null 2>&1
}

case $item:$action in
    brightness:get)
        v=$(brightnessctl -c backlight -m 2>/dev/null | head -n1 | cut -d, -f4 | tr -d %)
        echo "${v:-100}" ;;
    brightness:set)
        v=${3%%[.,]*}
        [ "${v:-0}" -ge 5 ] 2>/dev/null || v=5      # never fully dark
        brightnessctl -q -c backlight set "$v%" ;;
    run:*)
        swaync-client -cp -sw                       # close the panel first
        sleep 0.3
        case $action in
            picker) hyprpicker -a -f hex ;;
            screenshot|keybinds|wallpaper|power) exec "$here/$action.sh" ;;
        esac ;;
    *:status) if is_on; then echo true; else echo false; fi ;;
    *:set)    if [ "$SWAYNC_TOGGLE_STATE" = true ]; then turn on; else turn off; fi ;;
    *:toggle) if is_on; then turn off; else turn on; fi ;;
    *) sed -n '2,8s/^# \?//p' "$0" >&2; exit 1 ;;
esac
