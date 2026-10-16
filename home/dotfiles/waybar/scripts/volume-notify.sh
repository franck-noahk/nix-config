#!/usr/bin/env bash
# Adjust volume/mute via wpctl, then pop a mako toast with a progress bar
# showing the new level. Bound to the FN+F1/F2/F3 audio keys in hyprland.conf.

set -euo pipefail

SINK="@DEFAULT_AUDIO_SINK@"
NOTIFY_ID=91190

case "${1:-}" in
    up)   wpctl set-volume "$SINK" 5%+ -l 1.0 ;;
    down) wpctl set-volume "$SINK" 5%- ;;
    mute) wpctl set-mute "$SINK" toggle ;;
    *) echo "usage: $0 {up|down|mute}" >&2; exit 1 ;;
esac

status=$(wpctl get-volume "$SINK")
volume=$(awk '{printf "%d", $2 * 100}' <<< "$status")

if [[ "$status" == *MUTED* ]]; then
    notify-send -r "$NOTIFY_ID" -t 1500 -h "int:value:0" -i audio-volume-muted "Muted"
else
    if   (( volume >= 70 )); then icon=audio-volume-high
    elif (( volume >= 30 )); then icon=audio-volume-medium
    else icon=audio-volume-low
    fi
    notify-send -r "$NOTIFY_ID" -t 1500 -h "int:value:${volume}" -i "$icon" "Volume ${volume}%"
fi
