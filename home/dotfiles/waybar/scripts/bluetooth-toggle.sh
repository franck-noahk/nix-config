#!/usr/bin/env bash
# Toggle bluetooth radio power from waybar's bluetooth icon.

if bluetoothctl show | grep -q "Powered: yes"; then
    bluetoothctl power off
else
    bluetoothctl power on
fi
