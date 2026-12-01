#!/bin/bash
# Shutdown timer. "Shutdown Timer" in the power menu (shutdown.sh, $mainMod+V)
# arms it; the custom/shutdown-timer waybar pill counts it down, also above
# fullscreen windows through the fullscreen_clock.sh / fullscreen_peek.sh
# overlays, and a click on the pill cancels it.
#
# The whole state is one file holding the deadline (epoch seconds). A single
# background ticker re-reads it every second, so re-arming is rewriting the
# file and cancelling is deleting it; the ticker picks either up on its next
# tick. Each tick pokes waybar, so the pill costs nothing while no timer runs.
#
# Usage: shutdown_timer.sh start DURATION   "20", "20m", "20 min", "1h", "1 h 30 min"
#        shutdown_timer.sh cancel
#        shutdown_timer.sh left             time left, fails when no timer is armed
#        shutdown_timer.sh waybar           JSON for the waybar module
set -uo pipefail

SCRIPTS_DIR="$(dirname "$(readlink -f "$0")")"
RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
DEADLINE="$RUNTIME_DIR/shutdown-timer.deadline"
# shutdown.sh's single-instance lock: held while the power menu or an update
# terminal is open.
POWER_LOCK="${XDG_RUNTIME_DIR:-/tmp}/hypr-shutdown.lock"

# Matches "signal": 11 in waybar/config.jsonc -> SIGRTMIN+11.
refresh_bar() { pkill -RTMIN+11 waybar 2>/dev/null || true; }

# Atomic, so a concurrent reader never sees a half-written file.
write_deadline() { echo "$1" > "$DEADLINE.tmp" && mv -f "$DEADLINE.tmp" "$DEADLINE"; }

seconds_left() {
    local deadline
    deadline=$(cat "$DEADLINE" 2>/dev/null) || return 1
    echo $(( deadline - $(date +%s) ))
}

# 19:42, or 1:05:09 from an hour up.
fmt() {
    local s=$(( $1 < 0 ? 0 : $1 ))
    if (( s >= 3600 )); then
        printf '%d:%02d:%02d' $(( s / 3600 )) $(( s % 3600 / 60 )) $(( s % 60 ))
    else
        printf '%d:%02d' $(( s / 60 )) $(( s % 60 ))
    fi
}

# "20" / "20m" / "20 min" / "1h" / "1 h 30 min" -> minutes.
parse_minutes() {
    local s=${1,,}
    s=${s// /}
    if [[ $s =~ ^([0-9]+)(m|min)?$ ]]; then
        echo $(( 10#${BASH_REMATCH[1]} ))
    elif [[ $s =~ ^([0-9]+)h([0-9]+)?(m|min)?$ ]]; then
        echo $(( 10#${BASH_REMATCH[1]} * 60 + 10#${BASH_REMATCH[2]:-0} ))
    else
        return 1
    fi
}

# Never power off under a package transaction: pacman's own lock, or the power
# menu / update terminal being open.
busy() { [[ -e /var/lib/pacman/db.lck ]] || ! flock -n "$POWER_LOCK" true; }

tick() {
    exec 8>"$RUNTIME_DIR/shutdown-timer.lock"
    # A re-arm spawns a second ticker while the first is still running; that
    # one keeps going with the new deadline, so the newcomer just leaves. The
    # short wait covers a ticker that saw a cancel and is on its way out.
    flock -w 2 8 || exit 0

    local deadline now last ms
    last=$(date +%s)
    while deadline=$(cat "$DEADLINE" 2>/dev/null); do
        now=$(date +%s)
        # A gap means the machine was suspended. Freeze the countdown over it
        # instead of powering off the moment the lid opens.
        if (( now - last > 5 )); then
            deadline=$(( deadline + now - last - 1 ))
            [[ -f $DEADLINE ]] && write_deadline "$deadline"
        fi
        last=$now

        if (( now >= deadline )) && ! busy; then
            rm -f "$DEADLINE"
            refresh_bar
            "$SCRIPTS_DIR/graceful_quit.sh"
            exec loginctl poweroff
        fi

        refresh_bar
        # Wake on the second boundary so the pill never skips a second.
        ms=$(( 1000 - 10#$(date +%3N) ))
        sleep "$(( ms / 1000 )).$(printf '%03d' $(( ms % 1000 )))"
    done
    refresh_bar
}

case "${1:-}" in
    start)
        if ! mins=$(parse_minutes "${2:-}") || (( mins < 1 )); then
            notify-send "Shutdown timer" "Not a duration: '${2:-}'"
            exit 1
        fi
        write_deadline $(( $(date +%s) + mins * 60 ))
        setsid -f "$0" tick </dev/null &>/dev/null
        refresh_bar
        notify-send "Shutdown timer" \
            "Powering off at $(date -d "+$mins min" +%H:%M) (in $(fmt $(( mins * 60 )))). Click the bar pill to cancel."
        ;;
    cancel)
        [[ -f $DEADLINE ]] || exit 0
        rm -f "$DEADLINE"
        refresh_bar
        notify-send "Shutdown timer" "Cancelled — staying on."
        ;;
    left)
        left=$(seconds_left) || exit 1
        fmt "$left"
        ;;
    waybar)
        if ! left=$(seconds_left); then
            echo '{"text":""}'      # empty text hides the module
            exit 0
        fi
        class=active
        (( left <= 60 )) && class=soon
        at=$(date -d "@$(( $(date +%s) + left ))" +%H:%M)
        tooltip="Shutdown at $at — click to cancel"
        (( left <= 0 )) && tooltip="Held until the update / power menu closes — click to cancel"
        printf '{"text":"󰐥 %s","tooltip":"%s","class":"%s"}\n' "$(fmt "$left")" "$tooltip" "$class"
        ;;
    tick)
        tick
        ;;
    *)
        echo "Usage: $0 start DURATION | cancel | left | waybar" >&2
        exit 2
        ;;
esac
