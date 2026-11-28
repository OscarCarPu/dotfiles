-- Monitors.

-- Monitors matched by EDID description (serial) so port names like DVI-I-3/4 don't matter.
-- Dock monitors PARK at negative coordinates on connect (positions mirrored in
-- setup_monitors_by_serial.sh, which re-parks absent monitors): eDP-1 may have been
-- gap-shifted to 0x840 while undocked, so full-dock positions here would
-- overlap it and fire the "overlaps with other monitors" notification on
-- every re-dock. Negative X can never collide with eDP-1 (always at X>=0);
-- setup_monitors_by_serial.sh moves everything to its real position once the
-- outputs settle.
hl.monitor({ -- left (parked)
    output   = "desc:Acer Technologies Acer V226HQL LXLEE0524282",
    mode     = "1920x1080@60",
    position = "-3000x840",
    scale    = 1,
})
hl.monitor({ -- middle (parked)
    output    = "desc:Microstep MSI MP275G PC3M665802149",
    mode      = "1920x1080@60",
    position  = "-1080x0",
    scale     = 1,
    transform = 1,
})
hl.monitor({ -- main
    output   = "eDP-1",
    mode     = "1920x1080@60",
    position = "3000x840",
    scale    = 1,
})
-- Catch-all: place unknown monitors far off-screen so they never overlap.
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "10000x0",
    scale    = 1,
})
