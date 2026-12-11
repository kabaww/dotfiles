#!/bin/bash
# Claude Code status line, Powerlevel10k rainbow colors as flat blocks (no arrow separators):
# model | context bar + cache countdown | 5h limit | 7d limit | cwd | git branch
# Glyphs are Nerd Font: U+F252 hourglass, U+F062 arrow up. Colors follow ~/.p10k.zsh.
input=$(cat)
j() { echo "$input" | jq -r "$1 // empty" 2>/dev/null; }

esc=$(printf '\033')
rst="${esc}[0m"
fg() { printf '\033[38;5;%sm' "$1"; }
bg() { printf '\033[48;5;%sm' "$1"; }
HG=$''
UP=$''
# Segment icons (Nerd Font v3): robot, clock, calendar, folder open, git branch
I_MODEL='󰚩'; I_5H=''; I_7D=''; I_DIR=''; I_GIT=''

# OSC 8 hyperlink: link <url> <text>
link() { printf '\033]8;;%s\033\\%s\033]8;;\033\\' "$1" "$2"; }
# percent-encode a path for file:// URLs
urlenc() { jq -rn --arg p "$1" '$p | @uri' | sed 's/%2F/\//g'; }
# seconds until epoch -> "HH:mm" (hours keep counting past 24, e.g. "77:05"),
# "15m" under an hour, "~1m" under a minute (the line doesn't redraw every
# second, so no seconds)
until_reset() {
  local d=$(( $1 - $(date +%s) ))
  [ "$d" -le 0 ] && { echo "now"; return; }
  if [ "$d" -ge 3600 ]; then printf '%02d:%02d' $((d/3600)) $(((d%3600)/60))
  elif [ "$d" -ge 60 ]; then echo "$((d/60))m"
  else echo "~1m"; fi
}

# Segments: text, background and foreground (0-15 only: the terminal theme's colors, so the line follows the theme). Text may change
# the foreground mid-segment, but must restore it with $(fg <seg fg>), never
# $rst, which would also clear the segment's background.
# Optional 4th arg "nopad" drops the leading space, so the context bar starts
# flush with its block's left edge.
texts=(); bgs=(); fgs=(); pads=()
# PRIO (set before calling seg) decides what gets dropped on a narrow terminal:
# lowest first. 0 is never dropped.
prios=()
seg() { texts+=("$1"); bgs+=("$2"); fgs+=("$3"); pads+=("${4:-pad}"); prios+=("${PRIO:-0}"); }

# 1. Model
model=$(j '.model.display_name')
PRIO=4; [ -n "$model" ] && seg "${I_MODEL} $model" 7 0

# 2. Context bar + prompt cache countdown
F=7
used=$(j '.context_window.used_percentage')
if [ -n "$used" ]; then
  pct=$(printf '%.0f' "$used")
  if [ "$pct" -ge 70 ]; then c=1; elif [ "$pct" -ge 50 ]; then c=3; else c=2; fi
  filled=$(( pct / 10 )); [ "$filled" -gt 10 ] && filled=10
  bar=""
  for ((i=0;i<10;i++)); do [ "$i" -lt "$filled" ] && bar+="█" || bar+="░"; done
  ctx="$(fg $c)${bar} ${pct}%$(fg $F)"
else
  ctx="$(fg 0)ctx --$(fg $F)"
fi
exp=$(j '.prompt_cache.expires_at')
if [ -n "$exp" ]; then
  left=$(( ${exp%.*} - $(date +%s) ))
  if [ "$left" -le 0 ]; then ctx+=" $(fg 0)${HG} cold$(fg $F)"
  elif [ "$left" -lt 60 ]; then ctx+=" ${HG} ${left}s"
  else ctx+=" ${HG} $((left/60))m"; fi
fi
PRIO=0
# the bar is this block's icon, so it starts at the edge
[ -n "$used" ] && seg "$ctx" 8 $F nopad || seg "$ctx" 8 $F

# 3. Plan usage with reset, one segment per limit: "5h 42%↑ ⏳ 2h 10m"
# The arrow means usage is ahead of the clock: more of the limit used than
# of its window elapsed (window = $4 seconds, ending at resets_at).
five=$(j '.rate_limits.five_hour.used_percentage'); five_r=$(j '.rate_limits.five_hour.resets_at')
week=$(j '.rate_limits.seven_day.used_percentage'); week_r=$(j '.rate_limits.seven_day.resets_at')
limit() {
  [ -z "$2" ] && return
  local pct; pct=$(printf '%.0f' "$2")
  local s="$1 ${pct}%"
  if [ -n "$3" ]; then
    local left=$(( ${3%.*} - $(date +%s) ))
    local elapsed=$(( $4 - left )); [ "$elapsed" -lt 0 ] && elapsed=0
    [ $(( pct * $4 )) -gt $(( elapsed * 100 )) ] && s+="$(fg 1)${UP}$(fg $6)"
    s+=" ${HG} $(until_reset "${3%.*}")"
  fi
  seg "$s" "$5" "$6"
}
PRIO=5; limit "${I_5H} 5h" "$five" "$five_r" 18000 3 0
PRIO=3; limit "${I_7D} 7d" "$week" "$week_r" 604800 11 0

# 4. Current directory (clickable), last two path components, e.g. "projects/zeny"
cwd=$(j '.workspace.current_dir'); [ -z "$cwd" ] && cwd=$(j '.cwd')
if [ -n "$cwd" ]; then
  short=$(echo "$cwd" | awk -F/ '{ n=NF; if (n>=2 && $(n-1)!="") print $(n-1)"/"$n; else print $n }')
  [ -z "$short" ] && short="/"
  PRIO=1; seg "$(link "file://$(urlenc "$cwd")" "${I_DIR} $short")" 4 15
fi

# 5. Git branch, or worktree name
wt=$(j '.worktree.name'); [ -z "$wt" ] && wt=$(j '.workspace.git_worktree')
PRIO=2
if [ -n "$wt" ]; then
  seg "${I_GIT} wt:$wt" 2 0
elif [ -n "$cwd" ]; then
  br=$(git -C "$cwd" --no-optional-locks symbolic-ref --short HEAD 2>/dev/null || git -C "$cwd" --no-optional-locks rev-parse --short HEAD 2>/dev/null)
  # green when clean, yellow when modified, like p10k's vcs segment
  if [ -n "$br" ]; then
    vbg=2; [ -n "$(git -C "$cwd" --no-optional-locks status --porcelain 2>/dev/null | head -1)" ] && vbg=3
    seg "${I_GIT} $br" $vbg 0
  fi
fi

# Never wrap: Claude Code sets COLUMNS to the terminal width (tput can't see it).
# Visible width = text without escape codes, counted in characters (Nerd Font
# Mono glyphs are one cell), plus the block's padding. Drop the lowest-priority
# segment until the line fits, keeping a 2-column margin.
vwidth() { printf '%s' "$1" | perl -CS -pe 's/\e\][^\e]*\e\\//g; s/\e\[[0-9;]*m//g; $_ = length($_)'; }
n=${#texts[@]}
widths=(); total=0
for ((i=0;i<n;i++)); do
  w=$(( $(vwidth "${texts[i]}") + 1 )); [ "${pads[i]}" = nopad ] || w=$((w+1))
  widths+=("$w"); total=$((total+w))
done
max=$(( ${COLUMNS:-0} - 2 ))
keep=(); for ((i=0;i<n;i++)); do keep+=(1); done
if [ "${COLUMNS:-0}" -gt 0 ]; then
  for p in 1 2 3 4 5; do
    [ "$total" -le "$max" ] && break
    for ((i=0;i<n;i++)); do
      if [ "${prios[i]}" = "$p" ] && [ "${keep[i]}" = 1 ]; then keep[i]=0; total=$((total-widths[i])); fi
    done
  done
fi

# Render: padded flat blocks, back to back.
out=""
for ((i=0;i<n;i++)); do
  [ "${keep[i]}" = 1 ] || continue
  lead=" "; [ "${pads[i]}" = nopad ] && lead=""
  out+="$(bg "${bgs[i]}")$(fg "${fgs[i]}")${lead}${texts[i]} ${rst}"
done
printf '%s\n' "$out"
