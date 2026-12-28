-- Hyprland colours from theme/colors.css. Loaded by look.lua; can be run again
-- with hyprctl eval to pick up a palette change without a full reload.

package.loaded.palette = nil
local p = require("palette")

hl.config({
    general = {
        col = {
            active_border   = { colors = { p.rgb("accent"), p.rgb("accent-alt") }, angle = 45 },
            inactive_border = p.rgba("surface1", 0.67),
        },
    },

    decoration = {
        shadow = {
            color = p.rgba("crust", 0.6),
        },
    },
})
