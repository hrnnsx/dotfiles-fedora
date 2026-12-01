
-- Start desktop components when Hyprland launches

hl.on("hyprland.start", function()
    -- ASCII desktop shell (panel, notifications, launcher, OSD)
    -- Prevent duplicate instances
    hl.exec_cmd("pgrep -x quickshell >/dev/null || quickshell")

    -- Wallpaper daemon
    hl.exec_cmd("pgrep -x hyprpaper >/dev/null || (hyprpaper --config ~/.config/hypr/wallpaper/hyprpaper.conf >/tmp/hyprpaper.log 2>&1 &)")

    -- Clipboard history
    -- Text watcher
    hl.exec_cmd(
        "pgrep -f '[w]l-paste --type text --watch cliphist store' >/dev/null || " ..
        "(wl-paste --type text --watch cliphist store >/tmp/cliphist-text.log 2>&1 &)"
    )

    -- Image watcher
    hl.exec_cmd(
        "pgrep -f '[w]l-paste --type image --watch cliphist store' >/dev/null || " ..
        "(wl-paste --type image --watch cliphist store >/tmp/cliphist-image.log 2>&1 &)"
    )

    -- Idle management
    hl.exec_cmd("hypridle --config ~/.config/hypr/idle/hypridle.conf")
end)
