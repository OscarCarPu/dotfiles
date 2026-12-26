-- Autostart.

local DOTS = os.getenv("HOME") .. "/.dotfiles/hypr/scripts"

-- waybar runs as a runit user service (see runit/user/waybar/) — auto-restarts
-- on crash and waits for the Wayland socket before launching.
-- Wallpaper rotation, battery alerts and audio stack also run as runit user
-- services under ~/.local/share/runit/sv/ — see docs/system.md.
hl.on("hyprland.start", function()
    hl.exec_cmd(DOTS .. "/brightness.sh set 100")
    hl.exec_cmd(DOTS .. "/kbd_light.sh restore")
    hl.exec_cmd(DOTS .. "/monitor_watcher.sh")
    hl.exec_cmd(DOTS .. "/audio_watcher.sh")
    hl.exec_cmd("swaync")
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd(DOTS .. "/fullscreen_dnd.sh")
    hl.exec_cmd(DOTS .. "/fullscreen_clock.sh")
    hl.exec_cmd(DOTS .. "/startup_apps.sh")
    hl.exec_cmd("wl-paste --type text  --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    hl.exec_cmd("udiskie -a -n")
    hl.exec_cmd("awatcher")
end)

-- Legacy `exec` (as opposed to `exec-once`): runs at config parse time and
-- again on every reload, so a reload re-applies real monitor positions.
-- `config.reloaded` also fires on the initial parse, so this covers startup
-- too — do NOT also list it under `hyprland.start` or it runs twice at boot.
hl.on("config.reloaded", function()
    hl.exec_cmd(DOTS .. "/setup_monitors_by_serial.sh")
end)
