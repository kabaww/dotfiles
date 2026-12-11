#!/bin/sh
# Hyprland leaves the second monitor on an empty auto-created workspace at
# login, hiding workspace 4 (chill). Give each monitor its intended workspace.
sleep 3
hyprctl dispatch 'hl.dsp.focus({ monitor = "HDMI-A-1" })'
hyprctl dispatch 'hl.dsp.focus({ workspace = 4 })'
hyprctl dispatch 'hl.dsp.focus({ monitor = "DP-3" })'
hyprctl dispatch 'hl.dsp.focus({ workspace = 1 })'
