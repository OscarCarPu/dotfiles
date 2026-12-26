#!/bin/bash
set -euo pipefail

# Keyboard backlight for quick_menu.sh. Prints nothing on machines without one.
#
# tuxedo_keyboard does not read the real level at boot: sysfs says 0 while the
# keys may be lit. `restore` (Hyprland autostart) writes the remembered level,
# so hardware and sysfs agree again. `save` runs on the way down to catch
# changes made with the Fn keys.

STATE_FILE="${XDG_STATE_HOME:-$HOME/.local/state}/kbd_light_level"

shopt -s nullglob
leds=(/sys/class/leds/*kbd_backlight)
[ "${#leds[@]}" -gt 0 ] || exit 0
led="${leds[0]##*/}"

level() { brightnessctl -d "$led" get; }
max() { brightnessctl -d "$led" max; }

save() {
    mkdir -p "$(dirname "$STATE_FILE")"
    level > "$STATE_FILE"
}

emit_json() {
    local cur max icon='󰌐' label=off
    cur="$(level)"
    max="$(max)"
    [ "$cur" -gt 0 ] && icon='󰌌' label="$((cur * 100 / max))%"
    printf '{"icon":"%s","label":"%s","max":%s}\n' "$icon" "$label" "$max"
}

case "${1:-get}" in
    get)     emit_json ;;
    set)     brightnessctl -q -d "$led" set "${2:?level}"; save ;;
    save)    save ;;
    restore) brightnessctl -q -d "$led" set "$(cat "$STATE_FILE" 2>/dev/null || max)" ;;
    *)       echo "Usage: $0 [get|set <level>|save|restore]" >&2; exit 1 ;;
esac
