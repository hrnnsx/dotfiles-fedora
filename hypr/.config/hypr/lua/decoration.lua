hl.config({
    decoration = {
        rounding = 8,
        rounding_power = 2,

        active_opacity = 1.0,
        inactive_opacity = 0.94,

        shadow = {
            enabled = true,
            range = 12,
            render_power = 3,
            sharp = false,
            offset = "0 3",
            color = "rgba(00000033)",
        },

        blur = {
            enabled = true,
            size = 5,
            passes = 2,
            new_optimizations = true,
            noise = 0.02,
            contrast = 1.0,
            brightness = 1.0,
        },
    },
})
