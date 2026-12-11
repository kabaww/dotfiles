local p = require("lua.programs")
local mod = p.mainMod

-- Apps
hl.bind(mod .. " + RETURN", hl.dsp.exec_cmd(p.terminal))
hl.bind(mod .. " + E", hl.dsp.exec_cmd(p.fileManager))
hl.bind(mod .. " + V", hl.dsp.exec_cmd("copyq toggle"))
hl.bind(mod .. " + SPACE", hl.dsp.exec_cmd("vicinae toggle"))
hl.bind(mod .. " + B", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/launch_zen.sh"))
hl.bind(mod .. " + period", hl.dsp.exec_cmd("emote"))
hl.bind(mod .. " + SHIFT + C", hl.dsp.exec_cmd('hyprpicker | tr -d "\\n" | wl-copy'))
hl.bind(mod .. " + SHIFT + R", hl.dsp.exec_cmd("pkill -x waybar; sleep 0.4; uwsm app -- waybar"))
hl.bind("Print", hl.dsp.exec_cmd("flameshot gui"))
hl.bind(mod .. " + Print", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/screenrecord.sh"))

-- Windows
hl.bind(mod .. " + W", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/confirm_killactive.sh"))
hl.bind(mod .. " + SHIFT + W", hl.dsp.window.close())
hl.bind(mod .. " + P", hl.dsp.window.pseudo())
hl.bind(mod .. " + J", hl.dsp.layout("togglesplit")) -- dwindle
hl.bind(mod .. " + F", hl.dsp.window.fullscreen())
hl.bind(mod .. " + SHIFT + F", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

for _, d in ipairs({ "left", "right", "up", "down" }) do
	hl.bind(mod .. " + " .. d, hl.dsp.focus({ direction = d }))
end

-- Workspaces 1-10 (key 0 = workspace 10). Pull the workspace to the current monitor.
for i = 1, 10 do
	local key = i % 10
	hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = i, on_current_monitor = true }))
	hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

hl.bind(mod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))
hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Pass numpad keys through to chat apps
local chat = "class:^(vesktop|teamspeak\\-client)$"
hl.bind("KP_Divide", hl.dsp.pass({ window = chat }))
hl.bind("KP_Multiply", hl.dsp.pass({ window = chat }))

-- Media / volume / brightness
local locked_repeat = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), locked_repeat)
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), locked_repeat)
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), locked_repeat)
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), locked_repeat)
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), locked_repeat)
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), locked_repeat)

hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
