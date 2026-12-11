#!/bin/bash
# Waybar media helper. Usage: media.sh <prev|play|next|title|artist>
# Prints one JSON object. Empty text hides the module, so everything
# disappears when no player is running.
#   play   -> pause icon while playing, play icon while paused
#   artist -> also carries a progress class "pNN" (NN = 0..100 step 5)
field="$1"
empty='{"text":""}'

status=$(playerctl status 2>/dev/null)
case "$status" in
	Playing | Paused) ;;
	*) echo "$empty"; exit 0 ;;
esac

class=$(echo "$status" | tr '[:upper:]' '[:lower:]')

case "$field" in
	prev) text="󰒮" ;;
	next) text="󰒭" ;;
	play) [ "$status" = Playing ] && text="󰏤" || text="󰐊" ;;
	title | artist)
		# One playerctl call; fields separated by the ASCII unit separator.
		meta=$(playerctl metadata --format $'{{title}}\x1f{{artist}}\x1f{{position}}\x1f{{mpris:length}}' 2>/dev/null)
		IFS=$'\x1f' read -r title artist pos len <<< "$meta"
		if [ "$field" = title ]; then
			text="$title"
		else
			text="$artist"
			# Progress strip: position/length are microseconds.
			if [ "${len:-0}" -gt 0 ] 2>/dev/null && [ "${pos:-0}" -ge 0 ] 2>/dev/null; then
				pct=$(( pos * 100 / len ))
				[ "$pct" -gt 100 ] && pct=100
				class="$class p$(( pct / 5 * 5 ))"
			fi
		fi
		;;
	*) echo "$empty"; exit 0 ;;
esac

# Artist can be empty (podcasts, some browsers): keep the module so the
# progress strip still shows.
[ -z "$text" ] && [ "$field" != artist ] && { echo "$empty"; exit 0; }
[ -z "$text" ] && text=" "
jq -cn --arg t "$text" --arg c "$class" '{text: $t, class: ($c | split(" "))}'
