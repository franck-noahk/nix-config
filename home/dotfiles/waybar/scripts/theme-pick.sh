#!/usr/bin/env bash
# Wofi picker for the Omarchy-ported waybar themes.

set -euo pipefail

WAYBAR_DIR="$HOME/.config/waybar"
THEMES_DIR="$WAYBAR_DIR/themes"

mapfile -t SLUGS < <(find "$THEMES_DIR" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort)

LABELS=()
for slug in "${SLUGS[@]}"; do
    # title-case the slug for display: "tokyo-night" -> "Tokyo Night"
    label=$(echo "$slug" | sed -E 's/(^|-)([a-z])/\1\U\2/g; s/-/ /g')
    LABELS+=("$label")
done

CHOICE=$(printf '%s\n' "${LABELS[@]}" | wofi --dmenu --insensitive --prompt "Theme" --cache-file /dev/null)
[[ -z "$CHOICE" ]] && exit 0

for i in "${!LABELS[@]}"; do
    if [[ "${LABELS[$i]}" == "$CHOICE" ]]; then
        "$WAYBAR_DIR/scripts/theme-switch.sh" "${SLUGS[$i]}"
        exit 0
    fi
done

echo "No match for: $CHOICE" >&2
exit 1
