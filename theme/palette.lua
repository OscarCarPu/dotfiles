-- Palette for Hyprland, read from theme/colors.css so the colours live in one
-- place. Both `@define-color name #rrggbb;` and alias lines
-- (`@define-color accent @peach;`) are understood.
--
--   local p = require("palette")
--   p.rgb("accent")          --> "rgb(fab387)"
--   p.rgba("surface1", 0.6)  --> "rgba(45475a99)"

local M = {
    -- Radius scale, see the header of colors.css.
    radius = { lg = 10, sm = 6 },
}

local hex = {}
local path = os.getenv("HOME") .. "/.dotfiles/theme/colors.css"
local f = assert(io.open(path, "r"), "palette: cannot read " .. path)
local css = f:read("a")
f:close()

for name, value in css:gmatch("@define%-color%s+([%w%-_]+)%s+([^;]+);") do
    hex[name] = value
end

local function resolve(name, depth)
    local v = hex[name]
    assert(v, "palette: unknown colour '" .. name .. "'")
    if v:sub(1, 1) == "@" then
        assert((depth or 0) < 8, "palette: alias loop at '" .. name .. "'")
        return resolve(v:sub(2), (depth or 0) + 1)
    end
    return (v:gsub("^#", ""))
end

function M.rgb(name)
    return "rgb(" .. resolve(name) .. ")"
end

function M.rgba(name, alpha)
    return string.format("rgba(%s%02x)", resolve(name), math.floor(alpha * 255 + 0.5))
end

return M
