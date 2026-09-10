#!/usr/bin/env bash
# Switch the active Omarchy-ported theme: repoints themes/current, reloads
# waybar, and sets the matching wallpaper via hyprpaper.
#
# Usage: theme-switch.sh <theme-name>
#        theme-switch.sh --list

set -uo pipefail

WAYBAR_DIR="$HOME/.config/waybar"
THEMES_DIR="$WAYBAR_DIR/themes"
HYPRPAPER_CONF="$HOME/.config/hypr/hyprpaper.conf"

list_themes() {
    find "$THEMES_DIR" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort
}

if [[ "${1:-}" == "--list" || -z "${1:-}" ]]; then
    list_themes
    exit 0
fi

THEME="$1"
THEME_DIR="$THEMES_DIR/$THEME"

if [[ ! -d "$THEME_DIR" || ! -f "$THEME_DIR/colors.css" ]]; then
    echo "Unknown theme: $THEME" >&2
    echo "Available themes:" >&2
    list_themes >&2
    exit 1
fi

# 1. Point themes/current at the chosen theme (colors.css follows via its
#    existing symlink to themes/current/colors.css).
ln -sfn "$THEME" "$THEMES_DIR/current"

# 2. Restart waybar so it picks up the new stylesheet. Wait for the old
#    instance to actually exit before launching a new one, otherwise a slow
#    teardown leaves two bars running at once.
#    NixOS wraps the waybar binary, so the kernel-level process name (comm)
#    is ".waybar-wrapped", not "waybar" — pgrep/pkill -x never match it.
#    Match on the full command line instead.
if pgrep -f '(^|/)waybar($| )' >/dev/null 2>&1; then
    pkill -f '(^|/)waybar($| )' 2>/dev/null || true
    for _ in $(seq 1 30); do
        pgrep -f '(^|/)waybar($| )' >/dev/null 2>&1 || break
        sleep 0.1
    done
    # Still alive after 3s? Force it.
    pkill -9 -f '(^|/)waybar($| )' 2>/dev/null || true
    sleep 0.1
fi
setsid waybar >/tmp/waybar.log 2>&1 &
disown

# 3. Swap the wallpaper to the theme's first background image, if any.
WALLPAPER=$(find "$THEME_DIR/backgrounds" -maxdepth 1 -type f 2>/dev/null | sort | head -n1)

if [[ -n "$WALLPAPER" ]]; then
    # Persist across restarts/logins by rewriting hyprpaper.conf.
    if [[ -f "$HYPRPAPER_CONF" ]]; then
        sed -i "s|^\(\s*path\s*=\s*\).*|\1$WALLPAPER|" "$HYPRPAPER_CONF"
    fi

    # Apply live via hyprpaper's IPC, for every connected monitor. Every
    # step here is independently guarded — a single failed hyprctl call
    # (e.g. a monitor query hiccup) must never abort the rest of the script,
    # which is what silently skipped the live wallpaper swap before.
    if command -v hyprctl >/dev/null 2>&1; then
        hyprctl hyprpaper preload "$WALLPAPER" >/dev/null 2>&1

        MONITORS=$(hyprctl monitors -j 2>/dev/null | python3 -c '
import json, sys
try:
    mons = json.load(sys.stdin)
except Exception:
    mons = []
for m in mons:
    print(m.get("name", ""))
' 2>/dev/null)
        [[ -z "$MONITORS" ]] && MONITORS="eDP-1"

        while IFS= read -r MON; do
            [[ -z "$MON" ]] && continue
            hyprctl hyprpaper wallpaper "$MON,$WALLPAPER" >/dev/null 2>&1
        done <<< "$MONITORS"

        hyprctl hyprpaper unload unused >/dev/null 2>&1
    fi
fi

echo "Switched to theme: $THEME"
[[ -n "$WALLPAPER" ]] && echo "Wallpaper: $WALLPAPER"
