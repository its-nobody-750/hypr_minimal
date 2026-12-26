# hypr_minimal

A small Hyprland setup for a fresh Arch install. Flat, square, monochrome: no rounding, blur, shadows or animations. Official repos only, no AUR.

## Install

From the TTY, as your normal user (with sudo and a working connection):

```sh
sudo pacman -S --needed git
git clone https://github.com/its-nobody-750/hypr_minimal ~/hypr_minimal
cd ~/hypr_minimal && ./install.sh
```

Reboot and log in on tty1; Hyprland starts by itself. If it ever fails to start, log in on tty2 (Ctrl+Alt+F2) for a plain console.

`install.sh` installs `packages.txt` plus drivers for the GPU it finds, links the config, enables Bluetooth and NetworkManager, and makes zsh your shell. Existing files are moved to `~/.config-backup-<date>`. If another network service is in use, it asks before switching.

The config is symlinked, so keep the clone. Update with `git pull`.

## What's in it

| | |
|---|---|
| Bar, launcher, notifications | waybar, rofi, swaync |
| Lock, idle, night light | hyprlock, hypridle, hyprsunset |
| Apps | kitty, firefox, thunar, neovim, btop |
| Shell | zsh, starship |

## Keys

`Super+Ctrl+K` lists all of them.

| Key | Action |
|---|---|
| `Super+Return` / `B` / `E` | Terminal / browser / files |
| `Super+D` / `Tab` | Launcher / window switcher |
| `Super+N` or `Super+Ctrl+S` | Control panel: toggles, volume, brightness, media, notifications |
| `Super+Q` / `F` / `M` / `T` | Close / fullscreen / maximize / float |
| `Super+arrows` | Focus (`+Shift` resize, `+Alt` swap) |
| `Super+1..0` | Workspace (`+Shift` moves the window) |
| `Super+S` | Scratchpad (`+Shift` sends the window there) |
| `Super+V` | Clipboard history |
| `Super+Print` | Screenshot menu (`Super+Alt+S` area, `Super+Alt+F` screen) |
| `Super+Ctrl+W` / `Super+Shift+W` | Choose / random wallpaper |
| `Super+Shift+H` | Night light |
| `Super+Ctrl+L` / `Super+Ctrl+P` | Lock / power menu |

Panel buttons, in order: Wi-Fi, Bluetooth, speaker, microphone, keep awake, ignore lid close, night light; then screenshot, color picker, wallpaper, keybinds, power.

## Change things

- Apps and keys: `config/hypr/keybinds.lua`
- Monitors: `config/hypr/monitors.lua`
- Look and input: `config/hypr/hyprland.lua`
- Wallpapers: put images in `~/Pictures/Wallpapers`. The default is solid `#121212`.
- Shell extras for one machine: `~/.zshrc_custom`

Pair Bluetooth devices with Bluetooth Manager (`Super+D`, type "blue"). For fingerprint unlock, install and enroll with `fprintd`, then add `auth { fingerprint { enabled = true } }` to `hyprlock.conf`.

## License

GPL-3.0-or-later. The keybinds and look started from the [ML4W dotfiles](https://github.com/mylinuxforwork/dotfiles); none of its packages or tools are used.
