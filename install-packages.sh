#!/bin/bash
# Install every package listed in docs/packages.md, plus the `uv tool`
# dependencies that nvim's Python LSP/formatter needs.
#
# Skips sections marked as not managed by this repo:
#   - "Base system"                      (provided by the Artix install medium)
#   - "External programs (not via pacman)" (claude, bun)
#
# Uses yay for everything else: it falls back to pacman for repo packages and
# builds AUR ones in the same run.
set -euo pipefail

DOTFILES_DIR=$(cd "$(dirname "$0")" && pwd)
PACKAGES_MD="$DOTFILES_DIR/docs/packages.md"

if [ ! -f "$PACKAGES_MD" ]; then
    echo "Cannot find $PACKAGES_MD" >&2
    exit 1
fi

# --- bootstrap yay --------------------------------------------------------

if ! command -v yay >/dev/null 2>&1; then
    echo "yay not found; bootstrapping yay-bin from AUR..."
    sudo pacman -S --needed --noconfirm git base-devel
    tmpdir=$(mktemp -d)
    trap 'rm -rf "$tmpdir"' EXIT
    git clone https://aur.archlinux.org/yay-bin.git "$tmpdir/yay-bin"
    (cd "$tmpdir/yay-bin" && makepkg -si --noconfirm)
fi

# --- parse packages.md ----------------------------------------------------

# Parser lives in lib/packages.awk, shared with `install.sh --check` so the
# two cannot disagree about what the document declares.
mapfile -t pkgs < <(awk -f "$DOTFILES_DIR/lib/packages.awk" "$PACKAGES_MD")

if [ "${#pkgs[@]}" -eq 0 ]; then
    echo "No packages parsed from $PACKAGES_MD — aborting." >&2
    exit 1
fi

echo "Installing ${#pkgs[@]} packages from packages.md (repo + AUR via yay)..."
printf '  %s\n' "${pkgs[@]}"
yay -S --needed "${pkgs[@]}"

# --- uv-managed Python tooling for nvim -----------------------------------

if command -v uv >/dev/null 2>&1; then
    echo "Installing pyright + ruff via uv tool (nvim Python LSP/formatter)..."
    uv tool install pyright
    uv tool install ruff
else
    echo "uv not on PATH — skipping pyright/ruff." >&2
    echo "Open a new shell so PATH picks up uv, then re-run this script." >&2
fi

# --- Colab-like notebook kernel -------------------------------------------
# Python 3.12 (what Colab runs) + its usual scientific stack, registered as the
# "Python 3 (Colab)" kernel so any Jupyter picks it without activating a venv.

if command -v uv >/dev/null 2>&1; then
    COLAB_ENV="$HOME/.local/share/colab-env"
    echo "Building the Colab-like kernel in $COLAB_ENV..."
    uv venv --python 3.12 --allow-existing "$COLAB_ENV"
    uv pip install --python "$COLAB_ENV/bin/python" -r "$DOTFILES_DIR/configs/colab/requirements.txt"
    "$COLAB_ENV/bin/python" -m ipykernel install --user --name colab --display-name "Python 3 (Colab)"
fi

# --- TidalCycles (library + SuperDirt) --------------------------------------

if command -v cabal >/dev/null 2>&1 && command -v sclang >/dev/null 2>&1; then
    echo "Installing Tidal (cabal) and the SuperDirt quark (sclang)..."
    cabal update
    cabal_cfg=$(mktemp)
    cp "$HOME/.config/cabal/config" "$cabal_cfg" 2>/dev/null || true
    printf 'shared: True\nlibrary-vanilla: False\n' >>"$cabal_cfg"
    cabal --config-file="$cabal_cfg" install --lib tidal --overwrite-policy=always \
        --constraint='random source' --constraint='primitive source'
    rm -f "$cabal_cfg"
    sc_script=$(mktemp --suffix=.scd)
    echo 'Quarks.checkForUpdates({Quarks.install("SuperDirt"); 0.exit});' >"$sc_script"
    QT_QPA_PLATFORM=offscreen sclang -D "$sc_script" || true
    rm -f "$sc_script"
fi

# --- cargo-installed ESP32 tooling ----------------------------------------

echo "Installing espup + espflash via cargo (ESP32 toolchain)..."
rustup default stable
rustup component add rust-analyzer
cargo install --locked espup
cargo install --locked espflash
export PATH="$HOME/.cargo/bin:$PATH"
espup install

# --- bun-installed global JS tooling --------------------------------------

echo "Installing openspec via bun (spec-driven dev CLI)..."
bun add -g @fission-ai/openspec

# -- claude code -----------------------------------------------------------

if ! command -v claude >/dev/null 2>&1; then
    echo "Installing claude via curl..."
    curl -sSfL https://claude.ai/install.sh | bash
fi

# Android SDK platforms/build-tools are NOT managed here. The step assumed an
# `android-sdk` group that the AUR package never creates, so it silently
# skipped on every run — /opt/android-sdk stayed root:root 755 and no platform
# was ever installed. Rather than keep a step that only ever prints a warning,
# run sdkmanager by hand if you need it:
#
#   sudo /opt/android-sdk/cmdline-tools/latest/bin/sdkmanager --licenses
#   sudo /opt/android-sdk/cmdline-tools/latest/bin/sdkmanager \
#       "platforms;android-35" "build-tools;36.1.0"
#
# `adb`/`fastboot` come from `android-tools` and need none of this — just the
# `adbusers` group, which install.sh --system still handles.

# --- refresh running Hyprland env so new /etc/profile.d/*.sh takes effect -
# Newly installed packages may drop into /etc/profile.d/ (e.g. flatpak.sh
# adds XDG_DATA_DIRS so launchers see .desktop entries). The compositor
# was started before that file existed, so push the fresh values in.

if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
    echo "Refreshing Hyprland env (XDG_DATA_DIRS, PATH) from /etc/profile..."
    new_xdg=$(env -i HOME="$HOME" PATH=/usr/bin:/usr/sbin bash -lc 'printf %s "$XDG_DATA_DIRS"')
    new_path=$(env -i HOME="$HOME" PATH=/usr/bin:/usr/sbin bash -lc 'printf %s "$PATH"')
    hyprctl eval "hl.env(\"XDG_DATA_DIRS\", \"$new_xdg\")" >/dev/null
    hyprctl eval "hl.env(\"PATH\", \"$new_path\")" >/dev/null
fi

echo "Done."
