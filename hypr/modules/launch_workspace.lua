-- Open apps on the workspace they were launched from, even when they take a
-- while and you have moved on in the meantime.
--
-- Hyprland's misc:initial_workspace_tracking (default 1) only places the FIRST
-- window of a launch: launch Factorio from wofi on ws 3, hop to ws 1 while it
-- loads, and Steam's main window plus the game map on ws 1. Mode 2
-- ("persistent") is no fix: the long-lived Steam client would drag every later
-- game back to the workspace of its first launch.
--
-- launch() stamps LAUNCH_WORKSPACE=<ws>@<epoch> into the launcher's env, which
-- every child inherits. When a window maps, its /proc/<pid>/environ is read;
-- if the stamp is younger than TTL and the window landed elsewhere, it is moved
-- back silently (focus stays where you are).
--
-- Steam already running: `steam steam://rungameid/N` only hands the request to
-- the running client and exits, so the game inherits the client's old stamp.
-- launch-shims/steam (on PATH only for launch()ed processes) records the
-- request in $XDG_RUNTIME_DIR/launch-workspace/steam-<N>, and the game's
-- SteamAppId=N picks it up.

local M = {}

local TTL = 120 -- seconds a launch keeps claiming new windows
local SHIMS = os.getenv("HOME") .. "/.dotfiles/hypr/launch-shims"
local RECORDS = os.getenv("XDG_RUNTIME_DIR") .. "/launch-workspace"

local function read(path)
    local f = io.open(path, "rb")
    if not f then return nil end
    local data = f:read("a")
    f:close()
    return data
end

-- "<ws>@<epoch>" -> ws, epoch
local function parse(stamp)
    local ws, at = (stamp or ""):match("^(%d+)@(%d+)")
    return tonumber(ws), tonumber(at)
end

-- Bind target: run cmd with the active workspace stamped into its env.
function M.launch(cmd)
    return function()
        local ws = hl.get_active_workspace()
        if not ws or ws.special or not ws.id or ws.id < 1 then
            hl.exec_cmd(cmd)
            return
        end
        hl.exec_cmd(string.format('env LAUNCH_WORKSPACE=%d@%d PATH="%s:$PATH" %s',
            ws.id, os.time(), SHIMS, cmd))
    end
end

hl.on("window.open", function(w)
    if not w.pid or w.pid < 1 or not w.workspace or w.workspace.special then return end
    local env = read("/proc/" .. w.pid .. "/environ")
    if not env then return end
    env = "\0" .. env

    local ws, at = parse(env:match("\0LAUNCH_WORKSPACE=([^\0]*)"))
    local appid = env:match("\0SteamAppId=(%d+)")
    if appid then
        local sws, sat = parse(read(RECORDS .. "/steam-" .. appid))
        if sat and (not at or sat > at) then ws, at = sws, sat end
    end

    if ws and os.time() - at <= TTL and w.workspace.id ~= ws then
        hl.dispatch(hl.dsp.window.move({ workspace = ws, follow = false, window = w }))
    end
end)

return M
