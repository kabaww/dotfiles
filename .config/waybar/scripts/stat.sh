#!/bin/bash
# Waybar CPU/GPU block. Usage: stat.sh <cpu|gpu>
# Two-line text: dim "NAME usage%" over temperature. Class (high/critical)
# comes from whichever of usage/temperature is worse.
label() { printf '<span size="6144" alpha="65%%">%s</span>' "$1"; }

case "$1" in
	cpu)
		read -r _ a1 b1 c1 d1 e1 f1 g1 _ < /proc/stat
		sleep 0.3
		read -r _ a2 b2 c2 d2 e2 f2 g2 _ < /proc/stat
		total=$(( (a2+b2+c2+d2+e2+f2+g2) - (a1+b1+c1+d1+e1+f1+g1) ))
		idle=$(( (d2+e2) - (d1+e1) ))
		[ "$total" -gt 0 ] && usage=$(( 100 * (total - idle) / total )) || usage=0
		temp=$(sensors 2>/dev/null | awk '/Tctl/ {gsub(/[+°C]/, "", $2); print $2; exit}')
		name=CPU
		tip="CPU: ${usage}% usage"
		;;
	gpu)
		IFS=', ' read -r usage temp used total < <(nvidia-smi \
			--query-gpu=utilization.gpu,temperature.gpu,memory.used,memory.total \
			--format=csv,noheader,nounits 2>/dev/null)
		name=GPU
		tip="GPU: ${usage}% usage, VRAM ${used}/${total} MiB"
		;;
	*) echo '{"text":""}'; exit 0 ;;
esac

[ -z "$usage" ] || [ -z "$temp" ] && { echo '{"text":""}'; exit 0; }
temp=$(awk -v t="$temp" 'BEGIN { printf "%d", t + 0.5 }')

class=""
if [ "$usage" -ge 90 ] || [ "$temp" -ge 80 ]; then class=critical
elif [ "$usage" -ge 70 ] || [ "$temp" -ge 65 ]; then class=high; fi

jq -cn --arg t "$(label "$name ${usage}%")"$'\n'"${temp}°C" \
	--arg c "$class" --arg tip "$tip, ${temp}°C" \
	'{text: $t, class: $c, tooltip: $tip}'
