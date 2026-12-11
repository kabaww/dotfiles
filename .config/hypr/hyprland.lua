-- Hyprland config entry point. Modules live in ./lua/
-- Env vars are NOT set here: under uwsm they belong in ~/.config/uwsm/env.
-- Validate changes with: hl-check
require("lua.monitors")
require("lua.appearance")
require("lua.input")
require("lua.binds")
require("lua.rules")
require("lua.autostart")
