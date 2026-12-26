#!/bin/bash
set -euo pipefail

# Quick settings menu (wofi): keyboard light, performance, touchpad, dark/light.
# Opened by right-clicking the waybar custom/quick icon.

DIR="$(dirname "$(readlink -f "$0")")"

ICON='<span size="xx-large" rise="-2000">'
entry() { printf '%s%s</span>  %s\n' "$ICON" "$1" "$2"; }
field() { "$DIR/$1" get | jq -r ".$2"; }

menu() {
    local prompt="$1" rows="$2"
    wofi --dmenu --allow-markup --prompt "$prompt" --cache-file /dev/null \
        --width 380 --lines "$(($(grep -c '' <<< "$rows") + 1))" --insensitive \
        <<< "$rows" 2>/dev/null
}

kbd="$("$DIR/kbd_light.sh" get)"
perf="$(field power_profile.sh class)"
pad="$(field touchpad.sh class)"
theme="$("$DIR/theme.sh" get)"

ROWS=$(
    # Empty on machines without a keyboard backlight.
    [ -n "$kbd" ] && entry "$(jq -r .icon <<< "$kbd")" "Keyboard light: $(jq -r .label <<< "$kbd")"
    entry "$(field power_profile.sh text)" "Performance: $perf"
    entry "$(field touchpad.sh text)" "Touchpad: $([ "$pad" = enabled ] && echo on || echo off)"
    [ "$theme" = light ] && entry '󰖨' 'Theme: light' || entry '󰖔' 'Theme: dark'
)

CHOICE=$(menu "Settings" "$ROWS") || exit 0

case "${CHOICE##*  }" in
    'Keyboard light'*)
        max=$(jq -r .max <<< "$kbd")
        LEVELS=$(
            entry '󰌐' 'Off'
            for ((i = 1; i <= max; i++)); do entry '󰌌' "$((i * 100 / max))%"; done
        )
        LEVEL=$(menu "Keyboard light" "$LEVELS") || exit 0
        LEVEL=${LEVEL##*  }
        [ "$LEVEL" = Off ] && LEVEL=0%
        "$DIR/kbd_light.sh" set "$LEVEL" ;;
    'Performance'*) "$DIR/power_profile.sh" toggle ;;
    'Touchpad'*)    "$DIR/touchpad.sh" toggle ;;
    'Theme'*)       sleep 0.25; "$DIR/theme.sh" toggle ;;
esac
