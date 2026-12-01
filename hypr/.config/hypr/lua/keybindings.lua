
local apps = require("lua.applications")

local mod = "SUPER"
local shift = "SUPER + SHIFT"
local ctrl = "SUPER + CTRL"

local function bind(key, dispatcher, description)
    hl.bind(mod .. " + " .. key, dispatcher, {
        description = description,
    })
end

local function bind_shift(key, dispatcher, description)
    hl.bind(shift .. " + " .. key, dispatcher, {
        description = description,
    })
end

local function bind_ctrl(key, dispatcher, description)
    hl.bind(ctrl .. " + " .. key, dispatcher, {
        description = description,
    })
end

local function exec(command)
    return hl.dsp.exec_cmd(command)
end

-- Applications
bind("RETURN", exec(apps.terminal), "Open terminal")
bind("E", exec(apps.file_manager), "Open file manager")
bind("D", exec(apps.launcher), "Toggle application launcher")
bind("W", exec(apps.browser), "Open browser")

-- Clipboard
bind("V", exec("qs ipc call clipboard toggle"), "Toggle clipboard history")

-- Connectivity
bind_shift("W", exec("qs ipc call connectivity toggleWifi"), "Toggle Wi-Fi")
bind_shift("B", exec("qs ipc call connectivity toggleBluetooth"), "Toggle Bluetooth")

-- Session
bind_shift("Q", hl.dsp.exit(), "Log out")
hl.bind("SUPER + CTRL + SHIFT + Q",
    exec("systemctl poweroff"),
    { description = "Shut down" })

hl.bind("SUPER + CTRL + SHIFT + S",
    exec("systemctl suspend"),
    { description = "Suspend system" })

bind_ctrl("L", exec(apps.lock_screen), "Lock screen")
bind_shift("R", exec("hyprctl reload"), "Reload configuration")

-- Window management
bind("C", hl.dsp.window.close(), "Close active window")
bind_shift("F", hl.dsp.window.float({ action = "toggle" }), "Toggle floating")
bind("F", hl.dsp.window.fullscreen({ action = "toggle" }), "Toggle fullscreen")
bind("P", hl.dsp.window.pseudo(), "Toggle pseudo tiling")
bind_ctrl("J", hl.dsp.layout("togglesplit"), "Toggle split direction")

-- Focus and move windows
local directions = {
    H = "left",
    J = "down",
    K = "up",
    L = "right",
}

for key, direction in pairs(directions) do
    bind(key, hl.dsp.focus({ direction = direction }), "Focus " .. direction)
    bind_shift(key, hl.dsp.window.move({ direction = direction }), "Move window " .. direction)
end

local arrow_directions = {
    LEFT = "left",
    DOWN = "down",
    UP = "up",
    RIGHT = "right",
}

for key, direction in pairs(arrow_directions) do
    bind(key, hl.dsp.focus({ direction = direction }), "Focus " .. direction)
    bind_shift(key, hl.dsp.window.move({ direction = direction }), "Move window " .. direction)
end

-- Workspaces 1-10
for i = 1, 10 do
    local key = tostring(i % 10)

    bind(key, hl.dsp.focus({ workspace = i }), "Switch to workspace " .. i)
    bind_shift(key, hl.dsp.window.move({ workspace = i }), "Move window to workspace " .. i)
end

-- Scratchpad
bind("S", hl.dsp.workspace.toggle_special("magic"), "Toggle scratchpad")
bind_shift("S", hl.dsp.window.move({ workspace = "special:magic" }), "Move window to scratchpad")

-- Workspace navigation
hl.bind("SUPER + LEFT",
    hl.dsp.focus({ workspace = "e-1" }),
    { description = "Previous workspace" })

hl.bind("SUPER + RIGHT",
    hl.dsp.focus({ workspace = "e+1" }),
    { description = "Next workspace" })

-- Mouse window controls
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Screenshots
hl.bind("PRINT", exec("bash ~/.local/bin/screenshot full"), {
    description = "Full screenshot (save and copy)",
})

hl.bind("SHIFT + PRINT", exec("bash ~/.local/bin/screenshot area"), {
    description = "Area screenshot (save and copy)",
})

-- Notifications
bind_shift("D", exec("qs ipc call notifications history"), "Notification history")

-- Audio
hl.bind("XF86AudioRaiseVolume",
    exec("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),
    { locked = true, repeating = true })

hl.bind("XF86AudioLowerVolume",
    exec("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
    { locked = true, repeating = true })

hl.bind("XF86AudioMute",
    exec("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
    { locked = true })

hl.bind("XF86AudioMicMute",
    exec("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
    { locked = true })

-- Brightness
hl.bind("XF86MonBrightnessUp",
    exec("brightnessctl -d intel_backlight set 10%+ && qs ipc call osd brightness"),
    { locked = true, repeating = true })

hl.bind("XF86MonBrightnessDown",
    exec("brightnessctl -d intel_backlight set 10%- && qs ipc call osd brightness"),
    { locked = true, repeating = true })

-- Media player
hl.bind("XF86AudioNext", exec("playerctl next"), { locked = true })
hl.bind("XF86AudioPrev", exec("playerctl previous"), { locked = true })
hl.bind("XF86AudioPlay", exec("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPause", exec("playerctl play-pause"), { locked = true })

-- Cycle windows in the current workspace
hl.bind("ALT + Tab",
    hl.dsp.window.cycle_next(),
    { description = "Next window" })

hl.bind("ALT + SHIFT + Tab",
    hl.dsp.window.cycle_next({ next = false }),
    { description = "Previous window" })


-- Projector
hl.bind("SUPER + bracketleft",
    exec("~/.local/bin/projector-mirror"),
    { description = "Projector: Mirror" })

hl.bind("SUPER + bracketright",
    exec("~/.local/bin/projector-extend"),
    { description = "Projector: Extend" })

hl.bind("SUPER + backslash",
    exec("~/.local/bin/projector-reset"),
    { description = "Projector: Reset" })
