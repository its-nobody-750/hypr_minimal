-- Flat, square, monochrome. Keybinds: keybinds.lua, screens: monitors.lua

local HOME = os.getenv("HOME")
local border_active   = "rgba(e4e4e4ff)"
local border_inactive = "rgba(2f2f2fff)"

require("monitors")
require("keybinds")

-- Environment ---------------------------------------------------------------
hl.env("PATH", HOME .. "/.local/bin:" .. (os.getenv("PATH") or "/usr/bin"))
hl.env("XCURSOR_THEME", "Adwaita")
hl.env("XCURSOR_SIZE", "24")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "wayland")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("GDK_BACKEND", "wayland,x11,*")

-- Autostart -----------------------------------------------------------------
hl.on("hyprland.start", function()
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE"
        .. " && systemctl --user restart xdg-desktop-portal-hyprland xdg-desktop-portal"
        .. " ; systemctl --user start hyprpolkitagent")
    hl.exec_cmd("~/.config/hypr/scripts/gtk.sh")
    hl.exec_cmd("awww-daemon --no-cache")
    hl.exec_cmd("~/.config/hypr/scripts/wallpaper.sh restore")
    hl.exec_cmd("waybar")
    hl.exec_cmd("swaync")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("wl-paste --watch cliphist store")
end)

-- Look, input, behaviour ----------------------------------------------------
hl.config({
    general = {
        gaps_in = 2,
        gaps_out = 4,
        border_size = 1,
        col = { active_border = border_active, inactive_border = border_inactive },
        resize_on_border = true,
        extend_border_grab_area = 6,
        layout = "dwindle",
    },
    decoration = {
        rounding = 0,
        dim_inactive = true,
        dim_strength = 0.12,
        shadow = { enabled = false },
        blur = { enabled = false },
    },
    animations = { enabled = false },
    dwindle = { preserve_split = true },
    binds = { allow_workspace_cycles = true },
    input = {
        kb_layout = "us",
        follow_mouse = 1,
        touchpad = { natural_scroll = true, scroll_factor = 0.5, drag_lock = 0 },
    },
    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        force_default_wallpaper = 0,
        background_color = "rgba(121212ff)",
        initial_workspace_tracking = 1,
        on_focus_under_fullscreen = 1,
        allow_session_lock_restore = true,
    },
    xwayland = { force_zero_scaling = true },
})

-- A lone or fullscreen window gets no gaps and no border
hl.workspace_rule({ workspace = "w[tv1]", gaps_in = 0, gaps_out = 0, border_size = 0 })
hl.workspace_rule({ workspace = "f[1]",   gaps_in = 0, gaps_out = 0, border_size = 0 })

-- Touchpad gestures ---------------------------------------------------------
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
hl.gesture({ fingers = 4, direction = "pinchout", action = function()
    hl.dispatch(hl.dsp.window.fullscreen({ action = "set" }))
end })
hl.gesture({ fingers = 4, direction = "pinchin", action = function()
    hl.dispatch(hl.dsp.window.fullscreen({ action = "unset" }))
end })

-- Window rules --------------------------------------------------------------
local function floating(name, class, size)
    hl.window_rule({ name = name, match = { class = class }, float = true, center = true, size = size })
end
floating("pavucontrol", ".*org.pulseaudio.pavucontrol.*", "700 600")
floating("blueman", "blueman-manager", "800 600")
floating("share-picker", "hyprland-share-picker", "600 400")
floating("file-dialog", "xdg-desktop-portal-gtk", "800 600")
floating("floating-terminal", "floating", "1000 700")

hl.window_rule({
    name = "picture-in-picture",
    match = { title = [[^([Pp]icture[-\s]?[Ii]n[-\s]?[Pp]icture)(.*)$]] },
    float = true,
    pin = true,
    no_initial_focus = true,
})
