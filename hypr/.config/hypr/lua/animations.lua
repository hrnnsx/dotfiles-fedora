-- Animation curves
hl.curve("smooth", {
    type = "bezier",
    points = {
        { 0.25, 0.1 },
        { 0.25, 1.0 },
    },
})

hl.curve("snappy", {
    type = "bezier",
    points = {
        { 0.2, 0.8 },
        { 0.2, 1.0 },
    },
})

-- Global animations
hl.animation({
    leaf = "global",
    enabled = true,
    speed = 6,
    bezier = "smooth",
})

-- Window animations
hl.animation({
    leaf = "windows",
    enabled = true,
    speed = 4,
    bezier = "smooth",
})

hl.animation({
    leaf = "windowsIn",
    enabled = true,
    speed = 4,
    bezier = "snappy",
    style = "popin 85%",
})

hl.animation({
    leaf = "windowsOut",
    enabled = true,
    speed = 3,
    bezier = "smooth",
    style = "popin 85%",
})

-- Other animations
hl.animation({
    leaf = "fade",
    enabled = true,
    speed = 3,
    bezier = "smooth",
})

hl.animation({
    leaf = "layers",
    enabled = true,
    speed = 4,
    bezier = "smooth",
})

hl.animation({
    leaf = "workspaces",
    enabled = true,
    speed = 4,
    bezier = "smooth",
    style = "slide",
})
