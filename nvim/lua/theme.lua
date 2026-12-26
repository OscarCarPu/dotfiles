-- Follows the desktop dark/light switch (hypr/scripts/theme.sh).

local M = {}

function M.mode()
  local state = vim.env.XDG_STATE_HOME or (vim.env.HOME .. "/.local/state")
  local f = io.open(state .. "/theme-mode", "r")
  if not f then
    return "dark"
  end
  local mode = f:read "l"
  f:close()
  return mode == "light" and "light" or "dark"
end

function M.name()
  return M.mode() == "light" and "gruvbox_light" or "catppuccin"
end

function M.apply()
  require("nvconfig").base46.theme = M.name()
  require("base46").load_all_highlights()
  vim.cmd "redraw!"
  return M.name()
end

return M
