#!/usr/bin/env bash
# Keybind cheatsheet, bound to $mod+Shift+/ (the ? key).
# Parses ~/.config/hypr/hyprland.conf directly on every run, so it can never
# go stale — no list to hand-maintain when binds change.

HYPR_CONF="$HOME/.config/hypr/hyprland.conf"

python3 - "$HYPR_CONF" <<'PYEOF' | wofi --dmenu --prompt "Keybinds" --width 640 --lines 14 --cache-file /dev/null >/dev/null
import re, sys
from xml.sax.saxutils import escape

path = sys.argv[1]
variables = {}
binds = []

BIND_RE = re.compile(r'^\s*(bind[a-z]*)\s*=\s*(.*)$')
VAR_RE = re.compile(r'^\s*\$(\w+)\s*=\s*(.*)$')
MOD_NAMES = {'SUPER': 'Super', 'ALT': 'Alt', 'CTRL': 'Ctrl', 'CONTROL': 'Ctrl', 'SHIFT': 'Shift'}
MOUSE_NAMES = {'mouse:272': 'LMB', 'mouse:273': 'RMB', 'mouse:274': 'MMB'}


def resolve_inline(text, depth=0):
    if depth > 5 or '$' not in text:
        return text

    def sub(m):
        name = m.group(1)
        return resolve_inline(variables[name], depth + 1) if name in variables else m.group(0)

    return re.sub(r'\$(\w+)', sub, text)


with open(path, encoding='utf-8') as f:
    for raw in f:
        line = raw.split('#', 1)[0]
        vm = VAR_RE.match(line)
        if vm:
            variables[vm.group(1)] = vm.group(2).strip()
            continue
        bm = BIND_RE.match(line)
        if not bm:
            continue
        _, rest = bm.groups()
        parts = [p.strip() for p in rest.split(',', 3)]
        while len(parts) < 4:
            parts.append('')
        mods_raw, key_raw, dispatcher, args = parts
        mods_raw = resolve_inline(mods_raw)
        key_raw = resolve_inline(key_raw)
        args = resolve_inline(args)

        mods = [MOD_NAMES.get(m.strip().upper(), m.strip()) for m in mods_raw.split() if m.strip()]
        key = MOUSE_NAMES.get(key_raw, key_raw)
        combo = ' + '.join(mods + ([key] if key else []))

        if dispatcher == 'exec':
            action = args
        elif args:
            action = f"{dispatcher} {args}"
        else:
            action = dispatcher

        if combo:
            binds.append((combo, action.strip()))

if not binds:
    print("No binds found in hyprland.conf")
else:
    width = max(len(c) for c, _ in binds)
    for combo, action in binds:
        print(f"<b>{escape(combo.ljust(width))}</b>   {escape(action)}")
PYEOF
