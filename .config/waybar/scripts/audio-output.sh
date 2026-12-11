#!/bin/bash
# Audio output helper (no UI). Usage: audio-output.sh cycle | set <sink-name>
# The mixer popup lives in ~/.config/quickshell (qs ipc call mixer toggle).
sinks_json() { pactl --format=json list sinks; }

set_default() {
	pactl set-default-sink "$1"
	# Move running streams so the change is audible immediately.
	pactl --format=json list sink-inputs | jq -r '.[].index' | while read -r id; do
		pactl move-sink-input "$id" "$1"
	done
}

cycle() {
	mapfile -t names < <(sinks_json | jq -r '.[].name')
	[ "${#names[@]}" -gt 0 ] || exit 1
	cur=$(pactl get-default-sink)
	next=${names[0]}
	for i in "${!names[@]}"; do
		[ "${names[$i]}" = "$cur" ] && next=${names[$(( (i + 1) % ${#names[@]} ))]}
	done
	set_default "$next"
	desc=$(sinks_json | jq -r --arg n "$next" '.[] | select(.name == $n) | .description')
	notify-send -t 2000 "Audio output" "$desc"
}

case "$1" in
	cycle) cycle ;;
	set) [ -n "$2" ] && set_default "$2" ;;
	*) echo "usage: audio-output.sh cycle | set <sink-name>"; exit 1 ;;
esac
