#!/usr/bin/env bash
# Usage: ./install.sh           packages, services, config
#        ./install.sh --links   only link the config
set -euo pipefail
repo=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
backup="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"

say() { printf '\n:: %s\n' "$*"; }
ask() { local a; read -rp "$1 [y/N] " a; [[ $a == [yY]* ]]; }
active() { systemctl is-active --quiet "$1"; }
enabled() { systemctl is-enabled --quiet "$1" 2>/dev/null; }

[ "$EUID" -ne 0 ] || { echo "Run this as your normal user, not root."; exit 1; }

gpu_packages() {
    local dev vendors=""
    for dev in /sys/bus/pci/devices/*; do
        [[ $(<"$dev/class") == 0x03* ]] && vendors+=" $(<"$dev/vendor")"
    done
    echo mesa
    [[ $vendors == *0x8086* ]] && printf '%s\n' vulkan-intel intel-media-driver
    [[ $vendors == *0x1002* ]] && echo vulkan-radeon
    if [[ $vendors == *0x10de* ]]; then
        if ask "NVIDIA GPU found. Install nvidia-open-dkms? Needs a GTX 16xx, RTX or newer." >&2; then
            local k
            printf '%s\n' nvidia-open-dkms nvidia-utils
            for k in linux linux-lts linux-zen linux-hardened; do
                pacman -Qq "$k" >/dev/null 2>&1 && echo "$k-headers"
            done
        fi
    fi
    return 0
}

# link <path in repo> <target>: anything already there is moved to $backup
link() {
    local src="$repo/$1" dst="$2"
    [ "$(readlink -f "$dst")" = "$src" ] && return 0
    if [ -e "$dst" ] || [ -L "$dst" ]; then
        mkdir -p "$backup/$(dirname "${dst#"$HOME"/}")"
        mv "$dst" "$backup/${dst#"$HOME"/}"
        echo "backed up $dst"
    fi
    mkdir -p "$(dirname "$dst")"
    ln -s "$src" "$dst"
    echo "linked    $dst"
}

link_config() {
    local d v
    say "Linking config"
    for d in hypr waybar rofi kitty swaync starship.toml; do link "config/$d" "$HOME/.config/$d"; done
    for v in 3 4; do
        link "config/gtk-$v.0/settings.ini" "$HOME/.config/gtk-$v.0/settings.ini"
        link "config/gtk-$v.0/gtk.css" "$HOME/.config/gtk-$v.0/gtk.css"
    done
    link home/.zshrc "$HOME/.zshrc"
    link home/.zprofile "$HOME/.zprofile"
    mkdir -p "$HOME/Pictures/Wallpapers"
    [ ! -d "$backup" ] || echo "Old files are in $backup"
}

if [ "${1:-}" = --links ]; then link_config; exit 0; fi
[ $# -eq 0 ] || { sed -n '2,3s/^# //p' "$0"; exit 1; }
command -v pacman >/dev/null || { echo "This installer is for Arch Linux."; exit 1; }

say "Installing packages"
gpu=$(gpu_packages)
mapfile -t pkgs < <(grep -vE '^\s*(#|$)' "$repo/packages.txt"; echo "$gpu")
sudo pacman -Syu --needed "${pkgs[@]}"

link_config

say "Services"
sudo systemctl enable bluetooth.service
if ! enabled NetworkManager.service; then
    others=()
    for s in iwd systemd-networkd dhcpcd connman; do
        if active "$s.service" || enabled "$s.service"; then others+=("$s.service"); fi
    done
    if [ ${#others[@]} -eq 0 ]; then
        sudo systemctl enable NetworkManager.service
    else
        echo "Your network is currently run by: ${others[*]}"
        echo "The Wi-Fi toggle and nmtui need NetworkManager instead."
        echo "Switching takes effect after a reboot; you then reconnect Wi-Fi with nmtui."
        if ask "Switch to NetworkManager?"; then
            sudo systemctl disable "${others[@]}"
            sudo systemctl enable NetworkManager.service
        fi
    fi
fi

if [ "$(getent passwd "$USER" | cut -d: -f7)" != /usr/bin/zsh ]; then
    say "Making zsh your login shell (Hyprland starts from ~/.zprofile)"
    chsh -s /usr/bin/zsh
fi

say "Done. Reboot, then log in on tty1 and Hyprland starts."
