##!/usr/bin/env sh

# Color Palette
BLACK=0xff181926
WHITE=0xffcad3f5
RED=0xffed8796
GREEN=0xffa6da95
BLUE=0xff8aadf4
YELLOW=0xffeed49f
ORANGE=0xfff5a97f
MAGENTA=0xffc6a0f6
GREY=0xff939ab7
TRANSPARENT=0x00000000


export WHITE=0xffffffff

# -- Teal Scheme --
export BAR_COLOR=0xaa001f30
export ITEM_BG_COLOR=0xff003547
export ACCENT_COLOR=0xff2cf9ed
# Background colour: the bar (flat/floating) or the pills (islands).
# Switch with `sketchybar-color <name>`; the choice is kept in .color (gitignored).
#   teal:  Waybar colours (islands pill rgba(0,31,48,.62), a bit more opaque here
#          because macOS can't blur behind the pills)
#   black: pitch black, matches the notch
case "$(cat "$HOME/.config/sketchybar/.color" 2>/dev/null)" in
	black) export BAR_COLOR=0xff000000 PILL_COLOR=0xff000000 ;;
	*)     export PILL_COLOR=0xcc001f30 ;;  # teal: BAR_COLOR from the scheme above
esac

# -- Gray Scheme --
# export BAR_COLOR=0xff101314
# export ITEM_BG_COLOR=0xff353c3f
# export ACCENT_COLOR=0xffffffff

# -- Purple Scheme --
# export BAR_COLOR=0xff140c42
# export ITEM_BG_COLOR=0xff2b1c84
# export ACCENT_COLOR=0xffeb46f9

# -- Red Scheme ---
# export BAR_COLOR=0xff23090e
# export ITEM_BG_COLOR=0xff591221
# export ACCENT_COLOR=0xffff2453

# -- Blue Scheme --- 
# export BAR_COLOR=0xff021254
# export ITEM_BG_COLOR=0xff093aa8
# export ACCENT_COLOR=0xff15bdf9

# -- Green Scheme --
# export BAR_COLOR=0xff003315
# export ITEM_BG_COLOR=0xff008c39
# export ACCENT_COLOR=0xff1dfca1


# -- Orange Scheme --
# export BAR_COLOR=0xff381c02
# export ITEM_BG_COLOR=0xff99440a
# export ACCENT_COLOR=0xfff97716

# -- Yellow Scheme --
# export BAR_COLOR=0xff2d2b02
# export ITEM_BG_COLOR=0xff8e7e0a
# export ACCENT_COLOR=0xfff7fc17
