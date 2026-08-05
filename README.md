# mrtrotid-spicetify-config

Personal Spotify setup for **Linux** (CachyOS / Arch, Flatpak install): a light,
ad-free, minimal-UI client via [Spicetify](https://spicetify.app/) with a
**close-to-tray** behavior on close.

The goal was a low-RAM Spotify that keeps running in the background (like
Discord) on a machine with only 7.5 GiB of RAM.

## What's in the repo

```
mrtrotid-spicetify-config/
├── README.md
├── config-xpui.ini          # Spicetify config (theme, extensions, launch flags)
├── prefs                    # Global Spotify prefs (sanitized reference)
├── Users/
│   └── prefs                # Per-user Spotify prefs -> ui.minimize_to_tray=true
├── Themes/
│   └── text/
│       ├── color.ini        # "text" theme colors (spotify-tui look)
│       └── user.css         # text theme + SpotifyNoPremium CSS appended
└── Extensions/
    ├── adblock.js           # Blocks video/audio/promo ads (rxri/spicetify-extensions)
    ├── keyboardShortcut.js  # Extra keyboard shortcuts
    ├── webnowplaying.js     # Media keys / Now Playing integration
    ├── bookmark.js          # Bookmark songs
    └── loopyLoop.js         # Loop parts of a track
```

## Requirements

- **Linux** with Flatpak (tested on CachyOS/Arch)
- **Spotify** installed from Flathub: `com.spotify.Client`
- **spicetify-cli** installed (`spicetify --version` should work)

## Installation

### 1. Give Spicetify write access to the Spotify install

```bash
sudo chmod a+wr /var/lib/flatpak/app/com.spotify.Client/x86_64/stable/active/files/extra/share/spotify
sudo chmod a+wr -R /var/lib/flatpak/app/com.spotify.Client/x86_64/stable/active/files/extra/share/spotify/Apps
```

### 2. Copy the files to the right places

```bash
# Config (adjust paths for your user)
cp config-xpui.ini ~/.config/spicetify/config-xpui.ini

# Theme
mkdir -p ~/.config/spicetify/Themes/text
cp Themes/text/color.ini Themes/text/user.css ~/.config/spicetify/Themes/text/

# Extensions
mkdir -p ~/.config/spicetify/Extensions
cp Extensions/*.js ~/.config/spicetify/Extensions/
```

> Note: on this system the active Spicetify config dir is
> `~/.config/spicetify/` (not the legacy `~/.spicetify/`). Themes and
> extensions must live under `~/.config/spicetify/Themes` and
> `~/.config/spicetify/Extensions`, or `spicetify apply` will say
> `Theme "text" not found`.

### 3. Apply

```bash
spicetify backup apply
```

Then launch Spotify.

## Close-to-tray (background running) — Linux specific

Two things are needed. Both are already in the configs here, but here's how
they work:

### a) `ui.minimize_to_tray=true` in the **per-user** prefs

Spotify's setting *"Close button should minimize the Spotify window"* is stored
in the **per-user** prefs file, NOT the global one:

```bash
# Path:
#   ~/.var/app/com.spotify.Client/config/spotify/Users/<username>-user/prefs
#
# Add:
ui.minimize_to_tray=true
```

This key is silently dropped if you add it to the global `prefs` file instead.
The current Spotify keys for this setting (`desktop.settings.closeShouldMinimize`
in the UI) map to `ui.minimize_to_tray`.

### b) Grant the Flatpak direct session-bus access

With tray behavior enabled, the Flatpak's D-Bus proxy can drop the connection
and crash Spotify with `FATAL:dbus/bus.cc D-Bus connection was disconnected`.
Granting direct access to the session bus fixes it:

```bash
flatpak override --user --socket=session-bus com.spotify.Client
```

Now closing the window keeps Spotify running in the background. Restore it by
relaunching Spotify (single instance focuses the existing window), clicking the
tray icon, or via media keys. The tray icon requires a tray host on your
desktop (works on Hyprland with Quickshell, KDE Plasma, etc.).

## RAM optimizations

- `spotify_launch_flags = --renderer-process-limit=1` in `config-xpui.ini`
  caps Spotify to a single renderer process (biggest RAM win).
- `custom_apps` is empty (Spicetify Marketplace and lyrics-plus removed —
  they are heavy).
- Extensions trimmed to the 5 above; heavy ones (fullAppDisplay, popupLyrics,
  shuffle+, autoSkip*) dropped.
- A **Text** theme (spotify-tui look) instead of image-heavy themes.
- `SpotifyNoPremium` CSS (appended to `user.css`) hides upgrade buttons, ad
  placeholders, and download buttons.

## Security note

The real `prefs` files contain autologin tokens. This repo only ships
**sanitized** copies. Never commit `~/.var/app/.../config/spotify/prefs`
verbatim.

## Credits

- [spicetify-cli](https://github.com/spicetify/cli)
- [text theme](https://github.com/spicetify/spicetify-themes/tree/master/text) by darkthemer
- [adblock extension](https://github.com/rxri/spicetify-extensions)
- [SpotifyNoPremium](https://github.com/Daksh777/SpotifyNoPremium)
- keyboardShortcut, webnowplaying, bookmark, loopyLoop: Spicetify Marketplace default extensions
