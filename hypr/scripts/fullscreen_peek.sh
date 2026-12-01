#!/bin/bash
# Briefly shows the brightness and volume pills above a fullscreen window, so
# those keys give feedback there too (volume.sh / brightness.sh call this after
# every change). Same trick as fullscreen_clock.sh: a second waybar with the
# main config on the overlay layer, here only those two modules, only on the
# focused monitor and only while it shows a true-fullscreen window. It is
# killed PEEK_SECS after the last call, so holding a key keeps it up.
# It also repeats the clock overlay's right-hand pills (shutdown timer, low
# battery): both bars align their pills to the right edge, so this way the
# peek pills sit to their left instead of on top of them.
set -uo pipefail

PEEK_SECS=2

RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
WAYBAR_DIR="$HOME/.dotfiles/waybar"
CONFIG="$RUNTIME_DIR/waybar-peek.json"
DEADLINE="$RUNTIME_DIR/waybar-peek.deadline"
PIDFILE="$RUNTIME_DIR/waybar-peek.pid"

# Focused monitor, if its visible workspace has a true-fullscreen window
# (mode bit 2, as in fullscreen_clock.sh; a maximized window keeps the bar).
output=$(jq -rn --argjson m "$(hyprctl monitors -j)" --argjson c "$(hyprctl clients -j)" '
    $m[] | select(.focused) | . as $mon
    | select(any($c[]; .fullscreen >= 2
        and (.workspace.id == $mon.activeWorkspace.id
             or .workspace.id == $mon.specialWorkspace.id)))
    | .name') || exit 0
[[ -n "$output" ]] || exit 0

echo $(( $(date +%s%N) + PEEK_SECS * 1000000000 )) > "$DEADLINE"

# Key repeat runs this many times a second: one bar at a time.
exec 9>"$RUNTIME_DIR/waybar-peek.lock"
flock 9
pid=$(cat "$PIDFILE" 2>/dev/null)
[[ -n "$pid" && -d /proc/$pid ]] && exit 0
rm -f "$PIDFILE"

jq -n --arg o "$output" --arg inc "$WAYBAR_DIR/config.jsonc" \
    --slurpfile geo "$WAYBAR_DIR/geometry.json" '{
    include: [$inc],
    name: "fullscreen-peek",
    output: $o,
    layer: "overlay",
    exclusive: false,
    passthrough: true,
    "margin-top": -$geo[0].height,
    "modules-left": [],
    "modules-center": [],
    "modules-right": ["custom/brightness", "pulseaudio#speaker",
                      "custom/shutdown-timer", "battery#low"]
}' > "$CONFIG"

# The reaper must not inherit the lock fd, or it would hold the lock for its
# whole lifetime and block every later key press.
(
    waybar -c "$CONFIG" -s "$WAYBAR_DIR/style.css" &>/dev/null &
    bar=$!
    echo "$bar" > "$PIDFILE"
    while kill -0 "$bar" 2>/dev/null; do
        sleep 0.25
        (( $(date +%s%N) >= $(cat "$DEADLINE") )) && break
    done
    kill "$bar" 2>/dev/null
    rm -f "$PIDFILE"
) 9>&- &
disown
# Hold the lock until the pid is written, so a racing call sees it.
while [[ ! -s "$PIDFILE" ]]; do sleep 0.02; done
