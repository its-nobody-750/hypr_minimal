#!/usr/bin/env bash
# wallpaper.sh pick|random|restore|plain
# Put images in ~/Pictures/Wallpapers. "plain" is the solid background colour.
dir="$HOME/Pictures/Wallpapers"
state="${XDG_CACHE_HOME:-$HOME/.cache}/hypr-wallpaper"
color=121212

images() { find -L "$dir" -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) 2>/dev/null | sort; }

apply() {
    if [ -f "$1" ]; then awww img "$1" --transition-type none; else awww clear "$color"; fi
    printf '%s' "$1" > "$state"
}

case ${1:-pick} in
    pick)
        sel=$({ echo plain; images | while IFS= read -r f; do
                printf '%s\0icon\x1f%s\n' "${f#"$dir"/}" "$f"
            done; } | rofi -dmenu -i -p wallpaper -show-icons -theme ~/.config/rofi/wallpaper.rasi) || exit 0
        if [ "$sel" = plain ]; then apply ""; else apply "$dir/$sel"; fi
        ;;
    random)
        f=$(images | shuf -n 1)
        if [ -n "$f" ]; then apply "$f"; else notify-send "No wallpapers" "Add images to $dir"; fi
        ;;
    plain) apply "" ;;
    restore)
        for _ in $(seq 50); do awww query >/dev/null 2>&1 && break; sleep 0.1; done
        apply "$(cat "$state" 2>/dev/null)"
        ;;
esac
