#!/bin/bash
set -euo pipefail

# Toggle or step the keyboard backlight and emit JSON for the waybar custom/kbd-light
# module. Prints nothing (module hidden) on machines without one.
# The last lit level is kept in /tmp so turning it back on restores it.

STATE_FILE="/tmp/kbd_light_level"

shopt -s nullglob
leds=(/sys/class/leds/*kbd_backlight)
[ "${#leds[@]}" -gt 0 ] || exit 0
led="${leds[0]##*/}"

level() { brightnessctl -d "$led" get; }

emit_json() {
    local cur pct
    cur="$(level)"
    pct=$((cur * 100 / $(brightnessctl -d "$led" max)))
    if [ "$cur" -gt 0 ]; then
        printf '{"text":"󰌌 %s%%","class":"enabled","tooltip":"Keyboard light: on"}\n' "$pct"
    else
        printf '{"text":"󰌐 0%%","class":"disabled","tooltip":"Keyboard light: off"}\n'
    fi
}

set_level() {
    brightnessctl -q -d "$led" set "$1"
    pkill -RTMIN+12 waybar 2>/dev/null || true
}

toggle() {
    local cur target
    cur="$(level)"
    if [ "$cur" -gt 0 ]; then
        echo "$cur" > "$STATE_FILE"
        target=0
    else
        target="$(cat "$STATE_FILE" 2>/dev/null || brightnessctl -d "$led" max)"
    fi
    set_level "$target"
}

case "${1:-get}" in
    get)    emit_json ;;
    toggle) toggle ;;
    up)     set_level +1 ;;
    down)   set_level 1- ;;
    *)      echo "Usage: $0 [get|toggle|up|down]" >&2; exit 1 ;;
esac
