#!/bin/bash

export YDOTOOL_SOCKET="$HOME/.ydotool_socket"

ydotool mousemove --absolute -x 585 -y 140
sleep 0.05
ydotool click 0xC0
ydotool mousemove -x 20 -y 105
sleep 0.05
ydotool click 0xC0
ydotool mousemove -x 10 -y -20
sleep 0.05
ydotool click 0xC0
