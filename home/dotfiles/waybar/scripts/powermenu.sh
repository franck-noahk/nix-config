#!/usr/bin/env bash
# Power menu launched from waybar's power icon.

entries="󰌾 Lock\n󰒲 Suspend\n󰍃 Log Out\n󰜉 Restart\n󰐥 Shutdown"

selected=$(echo -e "$entries" | wofi --dmenu --insensitive --prompt "Power" --width 220 --lines 5 --cache-file /dev/null)

case "$selected" in
    *Lock*) hyprlock ;;
    *Suspend*) systemctl suspend ;;
    *"Log Out"*) hyprctl dispatch 'hl.dsp.exit()' ;;
    *Restart*) systemctl reboot ;;
    *Shutdown*) systemctl poweroff ;;
esac
