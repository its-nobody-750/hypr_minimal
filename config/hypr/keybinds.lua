-- Apps: change them here
local terminal    = "kitty"
local browser     = "firefox"
local filemanager = "thunar"

local S = "~/.config/hypr/scripts/"
local M = "SUPER + "

local function run(keys, cmd, desc) hl.bind(keys, hl.dsp.exec_cmd(cmd), { description = desc }) end
local function act(keys, action, desc) hl.bind(keys, action, { description = desc }) end

-- Applications
run(M .. "RETURN", terminal, "Terminal")
run(M .. "B", browser, "Browser")
run(M .. "E", filemanager, "File manager")
run(M .. "D", "pkill -x rofi || rofi -show drun", "App launcher")
run(M .. "Tab", "pkill -x rofi || rofi -show window", "Switch window")

-- Workspaces
for i = 1, 10 do
    act(M .. (i % 10), hl.dsp.focus({ workspace = i }), "Workspace " .. i)
    act(M .. "SHIFT + " .. (i % 10), hl.dsp.window.move({ workspace = i }), "Move window to workspace " .. i)
end
act(M .. "mouse_down", hl.dsp.focus({ workspace = "e+1" }), "Next workspace")
act(M .. "mouse_up", hl.dsp.focus({ workspace = "e-1" }), "Previous workspace")
act(M .. "S", hl.dsp.workspace.toggle_special("scratchpad"), "Toggle scratchpad")
act(M .. "SHIFT + S", function()
    hl.dispatch(hl.dsp.window.float({ action = "toggle" }))
    hl.dispatch(hl.dsp.window.move({ workspace = "special:scratchpad" }))
end, "Move window to scratchpad")

-- Windows
act(M .. "Q", hl.dsp.window.close(), "Close window")
run(M .. "SHIFT + Q", "hyprctl activewindow -j | jq -r '.pid // empty' | xargs -r kill", "Kill app and all its windows")
act(M .. "F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }), "Fullscreen")
act(M .. "M", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }), "Maximize")
act(M .. "T", hl.dsp.window.float({ action = "toggle" }), "Toggle floating")
run(M .. "SHIFT + T", S .. "float-all.sh", "Toggle floating for the whole workspace")
act(M .. "ALT + T", function()
    hl.dispatch(hl.dsp.window.float({ action = "toggle" }))
    hl.dispatch(hl.dsp.window.pin())
end, "Toggle floating and pinned")
act(M .. "J", hl.dsp.layout("togglesplit"), "Toggle split")
act(M .. "K", hl.dsp.layout("swapsplit"), "Swap split")
act(M .. "G", hl.dsp.group.toggle(), "Toggle window group")
for _, d in ipairs({ { "left", -100, 0 }, { "right", 100, 0 }, { "up", 0, -100 }, { "down", 0, 100 } }) do
    local dir, x, y = d[1], d[2], d[3]
    act(M .. dir, hl.dsp.focus({ direction = dir }), "Focus " .. dir)
    act(M .. "ALT + " .. dir, hl.dsp.window.swap({ direction = dir:sub(1, 1) }), "Swap window " .. dir)
    hl.bind(M .. "SHIFT + " .. dir, hl.dsp.window.resize({ x = x, y = y, relative = true }),
        { repeating = true, description = "Resize window " .. dir })
end
hl.bind(M .. "mouse:272", hl.dsp.window.drag(), { mouse = true, description = "Move window" })
hl.bind(M .. "mouse:273", hl.dsp.window.resize(), { mouse = true, description = "Resize window" })

-- Actions
run(M .. "N", "swaync-client -t -sw", "Control panel")
run(M .. "CTRL + S", "swaync-client -t -sw", "Control panel")
run(M .. "V", S .. "clipboard.sh", "Clipboard history")
run(M .. "PRINT", S .. "screenshot.sh", "Screenshot menu")
run(M .. "ALT + F", S .. "screenshot.sh screen", "Screenshot: full screen")
run(M .. "ALT + S", S .. "screenshot.sh area", "Screenshot: area")
run(M .. "SHIFT + W", S .. "wallpaper.sh random", "Random wallpaper")
run(M .. "CTRL + W", S .. "wallpaper.sh pick", "Choose wallpaper")
run(M .. "SHIFT + H", S .. "panel.sh night toggle", "Toggle night light")
run(M .. "CTRL + K", S .. "keybinds.sh", "Show keybinds")
run(M .. "CTRL + P", S .. "power.sh", "Power menu")
run(M .. "CTRL + L", S .. "power.sh lock", "Lock screen")
run(M .. "SHIFT + B", "pkill -x waybar; waybar", "Restart bar")
run(M .. "CTRL + B", "pkill -x waybar || waybar", "Toggle bar")
run(M .. "SHIFT + R", "hyprctl reload", "Reload Hyprland config")

-- Media keys (work on the lock screen too)
local function media(key, cmd, desc, rep)
    hl.bind(key, hl.dsp.exec_cmd(cmd), { locked = true, repeating = rep or false, description = desc })
end
media("XF86AudioRaiseVolume", "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+", "Volume up", true)
media("XF86AudioLowerVolume", "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-", "Volume down", true)
media("XF86AudioMute", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle", "Mute")
media("XF86AudioMicMute", "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle", "Mute microphone")
media("XF86MonBrightnessUp", "brightnessctl -e4 -n2 set 5%+", "Brightness up", true)
media("XF86MonBrightnessDown", "brightnessctl -e4 -n2 set 5%-", "Brightness down", true)
media("XF86AudioNext", "playerctl next", "Next track")
media("XF86AudioPrev", "playerctl previous", "Previous track")
media("XF86AudioPlay", "playerctl play-pause", "Play/pause")
media("XF86AudioPause", "playerctl play-pause", "Play/pause")
