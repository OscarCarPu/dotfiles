-- Hyprland colours from the active theme. Loaded by look.lua, and run again by
-- scripts/theme.sh (hyprctl eval) so a theme switch needs no full reload.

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
