# Log in on tty1 and Hyprland starts. Other TTYs stay plain consoles.
if [ -z "$WAYLAND_DISPLAY" ] && [ "$XDG_VTNR" = 1 ]; then
    exec start-hyprland
fi
