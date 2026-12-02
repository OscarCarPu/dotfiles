-- Look and feel. Colours come from theme/colors.css via palette.lua; the
-- radius scale is documented there too.

local p = require("palette")

-- Toolkit theming for everything Hyprland launches. A cursor theme or qt6ct
-- that is not installed falls back to the defaults, nothing breaks.
local CURSOR, CURSOR_SIZE = "catppuccin-mocha-peach-cursors", "24"
hl.env("XCURSOR_THEME", CURSOR)
hl.env("XCURSOR_SIZE", CURSOR_SIZE)
hl.env("HYPRCURSOR_THEME", CURSOR)
hl.env("HYPRCURSOR_SIZE", CURSOR_SIZE)
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")

hl.config({
    general = {
        gaps_in  = 5,
        gaps_out = { top = 10, right = 5, bottom = 10, left = 5 },

        border_size = 2,

        col = {
            active_border   = { colors = { p.rgb("accent"), p.rgb("accent-alt") }, angle = 45 },
            inactive_border = p.rgba("surface1", 0.67),
        },

        layout = "dwindle",
    },

    decoration = {
        rounding     = p.radius.lg,
        dim_inactive = true,
        dim_strength = 0.1,

        blur = {
            enabled  = true,
            size     = 6,
            passes   = 2,
            vibrancy = 0.17,
        },

        shadow = {
            enabled      = true,
            range        = 12,
            render_power = 3,
            color        = p.rgba("crust", 0.6),
        },
    },

    dwindle = {
        preserve_split = true,
    },

    cursor = {
        no_hardware_cursors = false,
    },

    animations = {
        enabled = true,
    },
})

hl.curve("easeOutExpo", { type = "bezier", points = { { 0.16, 1 }, { 0.3, 1 } } })

hl.animation({ leaf = "windows",    enabled = true, speed = 7,  bezier = "easeOutExpo" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 7,  bezier = "easeOutExpo", style = "popin 80%" })
hl.animation({ leaf = "border",     enabled = true, speed = 10, bezier = "easeOutExpo" })
hl.animation({ leaf = "fade",       enabled = true, speed = 7,  bezier = "easeOutExpo" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 6,  bezier = "easeOutExpo" })
-- Shell surfaces (wofi, notifications) fade out in ~0.2 s instead of the
-- window-length fade; shutdown.sh waits that long before Lock/Suspend so the
-- frozen frame of the closing menu is not what you see on return.
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 2, bezier = "easeOutExpo" })

-- Blur behind the shell surfaces. ignore_alpha skips the fully transparent
-- margins (floating bar, notification gaps) so only the panels are frosted.
hl.layer_rule({
    name  = "blur-shell",
    match = { namespace = "^(waybar|wofi|swaync-control-center|swaync-notification-window)$" },

    blur         = true,
    ignore_alpha = 0.5,
})
