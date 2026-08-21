#!/usr/bin/env bash
# Toggle blue light filter / night light using hyprsunset

WARM_TEMP=3800

if pidof hyprsunset >/dev/null 2>&1; then
    killall hyprsunset
    notify-send -a "Night Light" -i "display" "Night Light Disabled" "Color temperature reset to normal"
else
    nohup hyprsunset -t "$WARM_TEMP" >/dev/null 2>&1 &
    notify-send -a "Night Light" -i "display" "Night Light Enabled" "Color temperature set to ${WARM_TEMP}K"
fi
