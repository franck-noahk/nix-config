#!/usr/bin/env bash
# Keybind cheatsheet, bound to $mod+Shift+/ (the ? key).
# Asks the running Hyprland for its binds, so it always matches what is loaded.
# The text for each bind is its `description` in ~/.config/hypr/hyprland.lua.

hyprctl binds -j | python3 -c '
import json, sys
from xml.sax.saxutils import escape

MODS = [(64, "Super"), (4, "Ctrl"), (8, "Alt"), (1, "Shift")]
KEYS = {"mouse:272": "LMB", "mouse:273": "RMB", "mouse:274": "MMB", "slash": "/"}

rows = []
for bind in json.load(sys.stdin):
    key = bind["key"] or "code:{}".format(bind["keycode"])
    combo = [name for bit, name in MODS if bind["modmask"] & bit]
    combo.append(KEYS.get(key.lower(), key))
    rows.append((" + ".join(combo), bind["description"] or "(no description)"))

if not rows:
    print("No binds found")
else:
    width = max(len(combo) for combo, _ in rows)
    for combo, description in rows:
        print(f"<b>{escape(combo.ljust(width))}</b>   {escape(description)}")
' | wofi --dmenu --prompt "Keybinds" --width 640 --lines 14 --cache-file /dev/null >/dev/null
