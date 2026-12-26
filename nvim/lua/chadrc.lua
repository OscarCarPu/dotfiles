-- This file needs to have same structure as nvconfig.lua 
-- https://github.com/NvChad/ui/blob/v3.0/lua/nvconfig.lua
-- Please read that file to know all available options :( 

---@type ChadrcConfig
local M = {}

M.base46 = {
	theme = require("theme").name(),

	-- the stock light greys (comments, line numbers) are too faint
	changed_themes = {
		gruvbox_light = {
			base_30 = { grey = "#928374", grey_fg = "#7c6f64", grey_fg2 = "#6f645b", light_grey = "#665c54" },
			base_16 = { base03 = "#7c6f64" },
		},
	},

	-- hl_override = {
	-- 	Comment = { italic = true },
	-- 	["@comment"] = { italic = true },
	-- },
}

-- M.nvdash = { load_on_startup = true }
M.ui = {
  theme = require("theme").name()
}

return M
