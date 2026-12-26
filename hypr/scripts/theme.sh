#!/bin/bash
set -euo pipefail

# Dark (Catppuccin Mocha) / light (Gruvbox) switch. The files apps read are
# untracked links into theme/mocha or theme/gruvbox, so switching never dirties
# the repo. `init` only creates the links (used by install.sh), `apply` also
# updates everything already running.

THEME_DIR="$(cd "$(dirname "$(readlink -f "$0")")/../../theme" && pwd)"
STATE_FILE="${XDG_STATE_HOME:-$HOME/.local/state}/theme-mode"

mode() { cat "$STATE_FILE" 2>/dev/null || echo dark; }

link_files() {
    local flavor palette f
    if [ "$(mode)" = light ]; then
        flavor=gruvbox palette=gruvbox_light
    else
        flavor=mocha palette=catppuccin_mocha
    fi
    for f in "$THEME_DIR/$flavor"/*; do
        ln -sfn "$flavor/${f##*/}" "$THEME_DIR/${f##*/}"
    done
    # starship has no include, so its config is generated. Re-run this after
    # editing configs/starship.toml.
    sed "s/^palette = .*/palette = \"$palette\"/" "$THEME_DIR/../configs/starship.toml" \
        > "$THEME_DIR/starship.toml"
}

apply() {
    local scheme=prefer-dark gtk=Adwaita-dark icons=Papirus-Dark sock
    [ "$(mode)" = light ] && scheme=prefer-light gtk=Adwaita icons=Papirus-Light
    link_files

    # libadwaita, browsers and other portal clients follow these live.
    gsettings set org.gnome.desktop.interface color-scheme "$scheme"
    gsettings set org.gnome.desktop.interface gtk-theme "$gtk"
    gsettings set org.gnome.desktop.interface icon-theme "$icons"
    # Seeded real file (qt6ct rewrites it); running Qt apps may need a restart.
    [ -f "$HOME/.config/qt6ct/qt6ct.conf" ] &&
        sed -i "s/^icon_theme=.*/icon_theme=$icons/" "$HOME/.config/qt6ct/qt6ct.conf"

    hyprctl eval "dofile(os.getenv('HOME') .. '/.dotfiles/hypr/modules/colors.lua')" >/dev/null 2>&1 || true
    pkill -USR2 -x waybar 2>/dev/null || true
    pkill -USR1 -x kitty 2>/dev/null || true
    timeout 3 swaync-client -rs >/dev/null 2>&1 || true
    for sock in "${XDG_RUNTIME_DIR:-/tmp}"/nvim.*; do
        [ -S "$sock" ] || continue
        timeout 3 nvim --server "$sock" --remote-expr "v:lua.require'theme'.apply()" >/dev/null 2>&1 || true
    done
}

set_mode() {
    mkdir -p "$(dirname "$STATE_FILE")"
    echo "$1" > "$STATE_FILE"
    apply
}

case "${1:-get}" in
    get)    mode ;;
    init)   link_files ;;
    apply)  apply ;;
    toggle) [ "$(mode)" = light ] && set_mode dark || set_mode light ;;
    set)
        case "${2:-}" in
            dark|light) set_mode "$2" ;;
            *) echo "Usage: $0 set {dark|light}" >&2; exit 1 ;;
        esac
        ;;
    *) echo "Usage: $0 [get|init|apply|toggle|set <mode>]" >&2; exit 1 ;;
esac
