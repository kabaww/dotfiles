#!/bin/bash
# Dunst do-not-disturb helper. Usage: dnd.sh [status|toggle]
case "${1:-status}" in
	toggle)
		dunstctl set-paused toggle
		pkill -RTMIN+8 -x waybar
		;;
	status)
		paused=$(dunstctl is-paused 2>/dev/null) || { echo '{"text":"󰂛","class":"off","tooltip":"dunst is not running"}'; exit 0; }
		waiting=$(dunstctl count waiting 2>/dev/null)
		if [ "$paused" = true ]; then
			text="󰂛"; [ "${waiting:-0}" -gt 0 ] && text="󰂛 $waiting"
			echo "{\"text\":\"$text\",\"class\":\"dnd\",\"tooltip\":\"Do not disturb (${waiting:-0} waiting)\\nClick: resume · Right: last notification · Middle: dismiss all\"}"
		else
			echo '{"text":"󰂚","class":"on","tooltip":"Notifications on\nClick: do not disturb · Right: last notification · Middle: dismiss all"}'
		fi
		;;
esac
