-- Load custom plugins
hl.plugin.load(os.getenv("HOME") .. "/src/hyprland-plugins-ascii/hyprbars/hyprbars.so")
hl.plugin.load(os.getenv("HOME") .. "/src/imgborders-ascii/build/libimgborders.so")

-- Plugin configuration
hl.config({
    plugin = {
        hyprbars = {
            bar_height = 18,
            bar_color = "rgba(00000000)",
            bar_text_font = "JetBrainsMono NFM",
            bar_text_size = 15,
            bar_text_weight = "normal",
            bar_text_align = "left",
            bar_padding = 18,
            bar_button_padding = 0,
	    ["col.text"] = "rgb(ffc799)",
            bar_precedence_over_border = false,
        },

        imgborders = {
            image = os.getenv("HOME") .. "/.config/hypr/borders/ascii-border.png",
            sizes = {
                top = 18,
                right = 9,
                bottom = 9,
                left = 9,
            },
            insets = {
                top = 18,
                right = 0,
                bottom = 0,
                left = 0,
            },
            scale = 1.0,
            smooth = false,
            blur = false,
        },
    },
})

-- Ignore maximize requests from applications
hl.window_rule({
    name = "suppress-maximize-events",
    match = {
        class = ".*",
    },
    suppress_event = "maximize",
})

-- Dim titles of unfocused windows
hl.window_rule({
    name = "dim-unfocused-titles",
    match = {
        focus = false,
    },
    ["hyprbars:title_color"] = "rgb(707070)",
})

-- Google Meet popup: force tiling
hl.window_rule({
    name = "meet-auto-tile",
    match = {
        class = "^brave-browser$",
        title = "^Meet - wnd-.*",
    },
    tile = true,
})


