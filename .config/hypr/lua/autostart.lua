-- Everything goes through `uwsm app --` so it runs as a systemd scope.
-- Workspace placement is handled by the window rules in rules.lua.
local p = require("lua.programs")

hl.on("hyprland.start", function()
	-- Fallback; the cursor theme itself comes from ~/.config/uwsm/env.
	hl.exec_cmd("hyprctl setcursor WhiteSur-cursors 24")

	-- Background services
	hl.exec_cmd("uwsm app -- hyprpaper")
	hl.exec_cmd("uwsm app -- waybar")
	hl.exec_cmd("uwsm app -- hypridle")
	hl.exec_cmd("uwsm app -- hyprsunset")
	hl.exec_cmd("uwsm app -- vicinae server")
	hl.exec_cmd("uwsm app -- qs") -- popups: mixer, power, clipboard, bluetooth (IPC: qs ipc call <name> toggle)
	hl.exec_cmd("uwsm app -- copyq --start-server")
	hl.exec_cmd("uwsm app -- /usr/lib/goa-daemon --replace")
	-- hyprpolkitagent is already an enabled systemd user service.

	-- Guardrail: surface config errors (e.g. after a Hyprland update) as a notification.
	hl.exec_cmd([[sh -c 'sleep 3; e=$(hyprctl configerrors); [ -n "$e" ] && notify-send -u critical "Hyprland config errors" "$e"']])

	-- Workspace 1: terminal + Zen (work profile)
	hl.exec_cmd("uwsm app -- kitty --class work-term")
	hl.exec_cmd("uwsm app -- " .. p.browser .. ' -P "kabaww-work" --name "work-browser"')
	-- Workspace 2: kitty + tmux session
	hl.exec_cmd("uwsm app -- kitty --title tmux-dev tmux new-session -A -s krokis_media_dev")
	-- Workspace 3: intentionally empty
	-- Workspace 4: spotify_player + Zen (chill profile)
	hl.exec_cmd("uwsm app -- kitty --class spotify-player spotify_player")
	hl.exec_cmd("uwsm app -- " .. p.browser .. ' -P "kabaww-chill" --name "chill-browser"')
	-- Workspace 5: intentionally empty (comms clients being refactored)

	-- Land each monitor on its intended workspace (DP-3 -> 1, HDMI-A-1 -> 4).
	hl.exec_cmd("$HOME/.config/hypr/scripts/initial-focus.sh")
end)
