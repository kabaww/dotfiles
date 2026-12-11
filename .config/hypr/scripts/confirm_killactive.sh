#!/bin/sh

zenity --question --title="Confirm Window Close" --text="Are you sure you want to close the active window?"

if [ $? -eq 0 ]; then
    hyprctl dispatch 'hl.dsp.window.close()'
fi
