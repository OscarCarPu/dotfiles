-- Keybindings.

local DOTS = os.getenv("HOME") .. "/.dotfiles/hypr/scripts"
local launch = require("modules.launch_workspace").launch

local mainMod = "SUPER"

hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd(DOTS .. "/shutdown.sh"))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd("kitty"))
-- Apps open on the workspace wofi was opened from (modules/launch_workspace.lua).
hl.bind(mainMod .. " + R", launch("wofi --show drun"))
hl.bind(mainMod .. " + F", hl.dsp.exec_cmd("librewolf"))
hl.bind(mainMod .. " + P", hl.dsp.exec_cmd("spotify"))
hl.bind(mainMod .. " + S", hl.dsp.exec_cmd("librewolf https://soundcloud.com"))
hl.bind(mainMod .. " + M", hl.dsp.window.fullscreen())

-- Clipboard history (cliphist + wofi)
hl.bind(mainMod .. " + SHIFT + V",
    hl.dsp.exec_cmd('cliphist list | wofi --dmenu --prompt "Clipboard" | cliphist decode | wl-copy'))

-- Brightness control
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd(DOTS .. "/brightness.sh up"),   { repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(DOTS .. "/brightness.sh down"), { repeating = true })
hl.bind(mainMod .. " + F9",      hl.dsp.exec_cmd(DOTS .. "/brightness.sh up"),   { repeating = true })
hl.bind(mainMod .. " + F8",      hl.dsp.exec_cmd(DOTS .. "/brightness.sh down"), { repeating = true })

-- Volume control
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(DOTS .. "/volume.sh up"),   { repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(DOTS .. "/volume.sh down"), { repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd(DOTS .. "/volume.sh mute"))
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd(DOTS .. "/volume.sh mic-mute"))
hl.bind(mainMod .. " + F6",     hl.dsp.exec_cmd(DOTS .. "/volume.sh up"),   { repeating = true })
hl.bind(mainMod .. " + F5",     hl.dsp.exec_cmd(DOTS .. "/volume.sh down"), { repeating = true })
hl.bind(mainMod .. " + F3",     hl.dsp.exec_cmd(DOTS .. "/volume.sh mute"))

-- Touchpad toggle
hl.bind(mainMod .. " + F1", hl.dsp.exec_cmd(DOTS .. "/touchpad.sh toggle"))

-- Notification center
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("swaync-client -t -sw"))

-- Workspace and focus
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "l" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "r" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "u" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "d" }))
hl.bind(mainMod .. " + tab",   hl.dsp.window.cycle_next({}))

for i = 1, 10 do
    hl.bind(mainMod .. " + " .. (i % 10), hl.dsp.focus({ workspace = i }))
end

-- Legacy config only bound SHIFT + 1..8; kept as-is.
for i = 1, 8 do
    hl.bind(mainMod .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
end

hl.bind("CTRL + ALT + " .. mainMod .. " + comma",  hl.dsp.workspace.move({ monitor = "l" }))
hl.bind("CTRL + ALT + " .. mainMod .. " + period", hl.dsp.workspace.move({ monitor = "r" }))

hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Screenshot
hl.bind("Print",           hl.dsp.exec_cmd('grim -g "$(slurp)" - | wl-copy --type image/png'))
hl.bind("SHIFT + Print",   hl.dsp.exec_cmd('grim -o "$(hyprctl activeworkspace -j | jq -r .monitor)" - | wl-copy --type image/png'))

-- Wallpaper
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd(DOTS .. "/set_wallpaper.sh"))
