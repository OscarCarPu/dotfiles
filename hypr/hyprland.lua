-- Hyprland config (Lua). Ported from the legacy hyprland.conf — hyprlang is
-- deprecated since 0.55 and Hyprland now prefers ~/.config/hypr/hyprland.lua.
-- Wiki: https://wiki.hypr.land/Configuring/Start/
--
-- One module per concern under modules/. Visual changes live in look.lua and
-- the palette in ~/.dotfiles/theme/colors.css (read through palette.lua).

package.path = os.getenv("HOME") .. "/.dotfiles/theme/?.lua;" .. package.path

require("modules.monitors")
require("modules.autostart")
require("modules.look")
require("modules.input")
require("modules.rules")
require("modules.launch_workspace")
require("modules.binds")
