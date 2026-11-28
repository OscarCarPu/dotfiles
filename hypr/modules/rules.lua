-- Window rules (visual layer rules live in look.lua).

-- Wine/XWayland games (e.g. Celeste): honor focus activation requests so
-- keyboard input routes correctly after alt-tab.
hl.window_rule({
    name  = "xwayland-focus-on-activate",
    match = { xwayland = true },

    focus_on_activate = true,
})
