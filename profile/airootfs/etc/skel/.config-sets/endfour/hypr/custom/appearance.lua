-- User appearance overrides (visual only)
-- This file is loaded AFTER hyprland/shellOverrides/main.lua, so these values win.
-- See hyprland.lua at the end for the require() call.

hl.config({
    general = {
        col = {
            -- Light violet edge for the active window, graphite for inactive
            active_border = "rgba(d0bcfe99)",
            inactive_border = "rgba(3a3742aa)",
        },
    },

    decoration = {
        -- macOS-like rounded corners (squircle)
        rounding = 14,
        rounding_power = 2.5,

        -- Slight glass on windows: active stays nearly opaque, inactive a bit lighter
        active_opacity = 0.97,
        inactive_opacity = 0.90,

        -- Wide and soft shadow
        shadow = {
            enabled = true,
            range = 32,
            offset = { 0, 8 },
            render_power = 3,
            color = "rgba(00000055)",
            sharp = false,
        },

        blur = {
            enabled = true,
            size = 10,
            passes = 3,
            noise = 0.02,
            contrast = 0.92,
            vibrancy = 0.25,
            popups = true,
            popups_ignorealpha = 0.6,
            input_methods = true,
        },
    },
})

-- Soft spring with a small overshoot for windows and layer surfaces
hl.curve("glassSpring", {
    type = "bezier",
    points = { { 0.34, 1.28 }, { 0.30, 1.00 } },
})

hl.animation({
    leaf = "windowsIn",
    enabled = true,
    speed = 4.2,
    bezier = "glassSpring",
    style = "popin 85%",
})
hl.animation({
    leaf = "windowsOut",
    enabled = true,
    speed = 2.4,
    bezier = "emphasizedAccel",
    style = "popin 90%",
})
hl.animation({
    leaf = "layersIn",
    enabled = true,
    speed = 4.0,
    bezier = "glassSpring",
    style = "popin 92%",
})
hl.animation({
    leaf = "layersOut",
    enabled = true,
    speed = 2.2,
    bezier = "menu_accel",
    style = "popin 94%",
})
