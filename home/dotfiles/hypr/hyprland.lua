-- Hyprland config. Since 0.57 Hyprland only reads Lua; the old hyprland.conf
-- format is gone. Reference: https://wiki.hypr.land/configuring/
--
-- Hyprland reloads this file when you save it. To check it without loading it:
--   Hyprland --verify-config -c ~/.config/hypr/hyprland.lua

local mod = "SUPER" -- the Windows key
local terminal = "kitty"
local menu = "wofi --show drun"
local scripts = "~/.config/waybar/scripts/"

local cursor_theme = "catppuccin-mocha-dark-cursors"
local cursor_size = "24"

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

hl.env("XCURSOR_THEME", cursor_theme)
hl.env("XCURSOR_SIZE", cursor_size)

-- Runs once at login, not on config reloads.
hl.on("hyprland.start", function()
    hl.exec_cmd("hyprctl setcursor " .. cursor_theme .. " " .. cursor_size)
    hl.exec_cmd("waybar")
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("mako")
end)

hl.config({
    input = {
        kb_layout = "us",
        follow_mouse = 1,
        touchpad = {
            natural_scroll = true,
            tap_to_click = false,
        },
    },
    general = {
        gaps_in = 4,
        gaps_out = 8,
        border_size = 2,
        layout = "dwindle",
    },
    decoration = {
        rounding = 10,
    },
    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
    },
})

-- Keybinds -------------------------------------------------------------------
-- The description is what the cheatsheet (mod+Shift+/) shows, so give every
-- bind one.

local function bind(keys, description, action, opts)
    opts = opts or {}
    opts.description = description
    hl.bind(keys, action, opts)
end

local function run(command)
    return hl.dsp.exec_cmd(command)
end

bind(mod .. " + Return", "Terminal", run(terminal))
bind(mod .. " + Q", "Close window", hl.dsp.window.close())
bind(mod .. " + D", "App launcher", run(menu))
bind(mod .. " + E", "File manager", run("nemo"))
bind(mod .. " + B", "Browser", run("firefox"))
bind(mod .. " + SHIFT + E", "Log out", hl.dsp.exit())
bind(mod .. " + V", "Toggle floating", hl.dsp.window.float({ action = "toggle" }))
bind(mod .. " + F", "Toggle fullscreen", hl.dsp.window.fullscreen())
bind(mod .. " + SHIFT + N", "Network tray applet", run("nm-applet --indicator"))
bind(mod .. " + SHIFT + T", "Pick a theme", run(scripts .. "theme-pick.sh"))
bind(mod .. " + SHIFT + slash", "Keybind cheatsheet", run(scripts .. "keybind-help.sh"))

bind(mod .. " + H", "Focus left", hl.dsp.focus({ direction = "left" }))
bind(mod .. " + L", "Focus right", hl.dsp.focus({ direction = "right" }))
bind(mod .. " + K", "Focus up", hl.dsp.focus({ direction = "up" }))
bind(mod .. " + J", "Focus down", hl.dsp.focus({ direction = "down" }))

for i = 1, 9 do
    bind(mod .. " + " .. i, "Go to workspace " .. i, hl.dsp.focus({ workspace = i }))
    bind(mod .. " + SHIFT + " .. i, "Move window to workspace " .. i, hl.dsp.window.move({ workspace = i }))
end

bind(mod .. " + mouse:272", "Drag window", hl.dsp.window.drag(), { mouse = true })
bind(mod .. " + mouse:273", "Resize window", hl.dsp.window.resize(), { mouse = true })

-- locked: also works on the lock screen. repeating: repeats while held.
bind("XF86AudioMute", "Mute", run(scripts .. "volume-notify.sh mute"), { locked = true })
bind("XF86AudioLowerVolume", "Volume down", run(scripts .. "volume-notify.sh down"), { locked = true, repeating = true })
bind("XF86AudioRaiseVolume", "Volume up", run(scripts .. "volume-notify.sh up"), { locked = true, repeating = true })
