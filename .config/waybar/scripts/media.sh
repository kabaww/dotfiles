#!/bin/bash
# Waybar media helper.
#
#   media.sh watch
#       Long-running. Run by the hidden custom/media-watch module. Once a second
#       it makes ONE playerctl call; only when something visible changed does it
#       rewrite the per-module JSON files and send waybar SIGRTMIN+9, which makes
#       the media modules re-read them. It prints an empty module each tick, so
#       it dies of SIGPIPE when waybar goes away.
#   media.sh <prev|play|next|title|artist>
#       Print that module's current JSON (read from the files above).
#
# Empty text hides a module, so everything disappears when no player runs.
#   play   -> pause icon while playing, play icon while paused
#   artist -> also carries a progress class "pNN" (NN = 0..100 step 5)
dir="${XDG_RUNTIME_DIR:-/tmp}/waybar-media"
empty='{"text":""}'
fields=(prev play next title artist)

json() { jq -cn --arg t "$1" --arg c "$2" '{text: $t, class: ($c | split(" "))}'; }

watch() {
	mkdir -p "$dir"
	local last="" meta status title artist pos len key pct bucket class
	declare -A out
	while :; do
		# One playerctl call; fields separated by the ASCII unit separator.
		meta=$(playerctl metadata --format $'{{status}}\x1f{{title}}\x1f{{artist}}\x1f{{position}}\x1f{{mpris:length}}' 2>/dev/null)
		IFS=$'\x1f' read -r status title artist pos len <<< "$meta"
		case "$status" in Playing | Paused) ;; *) status="" ;; esac

		# Progress bucket: position/length are microseconds.
		bucket=""
		if [ -n "$status" ] && [ "${len:-0}" -gt 0 ] 2>/dev/null && [ "${pos:-0}" -ge 0 ] 2>/dev/null; then
			pct=$(( pos * 100 / len )); [ "$pct" -gt 100 ] && pct=100
			bucket="p$(( pct / 5 * 5 ))"
		fi

		key="$status"$'\x1f'"$title"$'\x1f'"$artist"$'\x1f'"$bucket"
		if [ "$key" != "$last" ]; then
			last=$key
			if [ -z "$status" ]; then
				for f in "${fields[@]}"; do out[$f]=$empty; done
			else
				class=${status,,}
				out[prev]=$(json "󰒮" "$class")
				out[next]=$(json "󰒭" "$class")
				if [ "$status" = Playing ]; then out[play]=$(json "󰏤" "$class"); else out[play]=$(json "󰐊" "$class"); fi
				if [ -n "$title" ]; then out[title]=$(json "$title" "$class"); else out[title]=$empty; fi
				# Artist can be empty (podcasts, some browsers): keep the module
				# so the progress strip still shows.
				out[artist]=$(json "${artist:- }" "$class${bucket:+ $bucket}")
			fi
			for f in "${fields[@]}"; do
				printf '%s\n' "${out[$f]}" > "$dir/$f.json.tmp" && mv -f "$dir/$f.json.tmp" "$dir/$f.json"
			done
			pkill -RTMIN+9 -x waybar
		fi

		echo "$empty" || exit 0
		sleep 1
	done
}

case "$1" in
	watch) watch ;;
	prev | play | next | title | artist) cat "$dir/$1.json" 2>/dev/null || echo "$empty" ;;
	*) echo "$empty" ;;
esac
