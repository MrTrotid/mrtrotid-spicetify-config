#!/usr/bin/env bash
# Install this repo's Spotify (Flatpak) + Spicetify setup on Linux.
# Run from inside the repo:  ./install.sh
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SPOTIFY_PATH="/var/lib/flatpak/app/com.spotify.Client/x86_64/stable/active/files/extra/share/spotify"
PREFS_GLOBAL="$HOME/.var/app/com.spotify.Client/config/spotify/prefs"

if ! command -v spicetify >/dev/null 2>&1; then
    echo "spicetify not found. Install it first: https://spicetify.app/docs/getting-started"
    exit 1
fi

if [ ! -d "$SPOTIFY_PATH/Apps" ]; then
    echo "Flatpak Spotify not found at $SPOTIFY_PATH"
    exit 1
fi

echo "==> Granting spicetify write access to Spotify (needs sudo) =="
sudo chmod a+wr "$SPOTIFY_PATH"
sudo chmod a+wr -R "$SPOTIFY_PATH/Apps"

echo "==> Installing config, theme, extensions =="
mkdir -p "$HOME/.config/spicetify/Themes/text" "$HOME/.config/spicetify/Extensions"
cp "$SCRIPT_DIR/config-xpui.ini" "$HOME/.config/spicetify/config-xpui.ini"
cp "$SCRIPT_DIR/Themes/text/color.ini" "$SCRIPT_DIR/Themes/text/user.css" "$HOME/.config/spicetify/Themes/text/"
cp "$SCRIPT_DIR/Extensions/"*.js "$HOME/.config/spicetify/Extensions/"

echo "==> Setting per-user close-to-tray pref =="
USER_PREFS_DIR="$HOME/.var/app/com.spotify.Client/config/spotify/Users"
USER_PREFS=""
if [ -n "$(find "$USER_PREFS_DIR" -name prefs 2>/dev/null | head -1)" ]; then
    USER_PREFS="$(find "$USER_PREFS_DIR" -name prefs 2>/dev/null | head -1)"
fi
if [ -n "$USER_PREFS" ]; then
    grep -q '^ui.minimize_to_tray=' "$USER_PREFS" \
        && sed -i 's/^ui.minimize_to_tray=.*/ui.minimize_to_tray=true/' "$USER_PREFS" \
        || echo 'ui.minimize_to_tray=true' >> "$USER_PREFS"
    echo "   wrote ui.minimize_to_tray=true -> $USER_PREFS"
else
    echo "   WARNING: no per-user prefs found; add ui.minimize_to_tray=true manually."
    echo "   See README (close-to-tray section)."
fi

echo "==> Granting Flatpak direct session-bus access (fixes tray dbus crash) =="
flatpak override --user --socket=session-bus com.spotify.Client

echo "==> Applying spicetify =="
spicetify backup apply

echo
echo "Done. Launch Spotify: flatpak run com.spotify.Client"
