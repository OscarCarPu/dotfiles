-- Input devices.

hl.config({
    input = {
        kb_layout          = "es",
        numlock_by_default = true,
        follow_mouse       = 1,
        accel_profile      = "adaptive",
        sensitivity        = 0.8,
    },
})

-- Behaviour (dpms, swallow, focus).

hl.config({
    misc = {
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        mouse_move_enables_dpms  = true,
        key_press_enables_dpms   = true,
        vrr                      = 1,
        enable_swallow           = true,
        swallow_regex            = "^(kitty)$",
        focus_on_activate        = true,
    },
})
