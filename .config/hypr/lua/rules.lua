-- Persistent workspaces 1-5 (names are used by waybar's icon map)
local names = { "work", "code", "edit", "chill", "comms" }
for i, name in ipairs(names) do
	hl.workspace_rule({ workspace = tostring(i), default_name = name, persistent = true })
end
hl.workspace_rule({ workspace = "1", monitor = "DP-3", default = true })
hl.workspace_rule({ workspace = "4", monitor = "HDMI-A-1", default = true })

-- Route apps to workspaces (silent = don't steal focus)
local function assign(name, match, ws)
	hl.window_rule({ name = name, match = match, workspace = ws .. " silent" })
end
assign("assign-work-browser", { class = "work-browser" }, 1)
assign("assign-work-term", { class = "work-term" }, 1)
assign("assign-tmux-dev", { title = "tmux-dev" }, 2)
assign("assign-dev-browser", { class = "dev-browser" }, 3)
assign("assign-chill-browser", { class = "chill-browser" }, 4)
assign("assign-spotify-player", { class = "spotify-player" }, 4)

-- Starting positions (only apply when these windows float)
hl.window_rule({ name = "move-right-browsers", match = { class = "^(dev-browser|chill-browser)$" }, move = "monitor_w*0.5 0" })
hl.window_rule({ name = "move-left-apps", match = { class = "^(work-browser|legcord)$" }, move = "0 0" })

-- Floating
hl.window_rule({ name = "float-flameshot", match = { class = "flameshot" }, float = true })
hl.window_rule({ name = "float-pip", match = { title = "Picture-in-Picture" }, float = true })

-- Games / sim apps
hl.window_rule({ name = "pseudo-projectg", match = { class = "projectg.exe" }, pseudo = true })
hl.window_rule({ name = "immediate-littlenavmap", match = { class = "^(littlenavmap\\.exe)$" }, immediate = true })
hl.window_rule({ name = "focus-flightsim", match = { class = "^(FlightSimulator\\.exe)$" }, focus_on_activate = true })

-- Ignore maximize requests from apps
hl.window_rule({ name = "suppress-maximize-events", match = { class = ".*" }, suppress_event = "maximize" })

-- Fix XWayland dragging (empty class/title = XWayland quirk)
hl.window_rule({
	name = "fix-xwayland-drags",
	match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
	no_focus = true,
})

-- Layer rules
hl.layer_rule({ name = "blur-quickshell", match = { namespace = "^qs-.*$" }, blur = true, ignore_alpha = 0.05 })
-- Bars are named in waybar/config.jsonc ("main"/"secondary"), which becomes the layer namespace.
hl.layer_rule({ name = "blur-waybar", match = { namespace = "^(main|secondary|waybar)$" }, blur = true, ignore_alpha = 0.3 })
hl.layer_rule({ name = "blur-vicinae", match = { namespace = "vicinae" }, blur = true, ignore_alpha = 0 })
hl.layer_rule({ name = "blur-notifications", match = { namespace = "notifications" }, blur = true })
