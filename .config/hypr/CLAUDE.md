# Hyprland config (baseline)

Hyprland 0.57.x, **Lua config**, run under **uwsm** (greetd → `uwsm start hyprland-uwsm.desktop`). Two monitors (DP-3 1080p@144 left, HDMI-A-1 1080p@60 right), NVIDIA. Dotfiles are tracked with the bare repo alias: `dotconf` (`git --git-dir=$HOME/.dotfiles --work-tree=$HOME`).

## Layout
- `hyprland.lua` — entry point, only `require("lua.<module>")` calls.
- `lua/` — `monitors`, `appearance` (look, animations, misc), `input`, `binds`, `rules` (workspace/window/layer rules), `autostart`, `programs` (shared constants: mainMod, terminal, browser...).
- `scripts/` — helper scripts used by binds. `hypridle.conf`, `hyprlock.conf`, `hyprpaper.conf` — companion tools (legacy hyprlang syntax, still correct for those tools).
- Env vars live in `~/.config/uwsm/env` and `env-hyprland`, **not** `hl.env` (systemd-launched apps never see `hl.env`). They apply at next login.
- Old pre-migration configs: `~/.config/hypr-legacy-backup/` (reference only).

## Workflow
- After ANY change run `hl-check` (`~/.local/bin/hl-check`, wraps `Hyprland --verify-config`). A `dotconf` pre-commit hook runs it for `.config/hypr/` changes.
- `hl-check` only validates syntax and structure. It does NOT validate dispatcher arguments: bogus keys such as `focus({ bogus = true })` pass. `hyprctl dispatch` also returns `ok` for them.
- After reload check `hyprctl configerrors`. Login also notifies on config errors.
- `hyprland.start` only fires once at compositor start; `hyprctl reload` does not rerun autostart.
- If `hyprland.lua` is missing, Hyprland silently generates a default one (this once hid the user's real config). Never leave a stray `hyprland.conf` here.

## Lua API gotchas (verified against v0.57.2 source/behavior)
- `hyprctl dispatch` takes a **Lua expression**: `hyprctl dispatch 'hl.dsp.focus({ workspace = 2 })'`. The old `hyprctl dispatch workspace 2` syntax fails.
- `hl.dsp.dpms` takes a table: `{ action = "on" | "off" | "toggle", monitor? }`. Any non-table argument (e.g. `dpms("off")`) **silently defaults to toggle**. Do not run dpms commands against the live session while testing — it turned the user's monitors off once and required a reboot.
- Unknown rule keys abort the enclosing function: `exec_cmd(cmd, { silent = true })` raised `unknown effect 'silent'` and killed the whole autostart handler. Use `{ workspace = "N silent" }` if exec rules are needed (not used now: `uwsm app --` breaks PID-based exec rules, so placement is done by window rules).
- Window rule `workspace` field must be a string (`"1 silent"`), not a table.
- `hl.workspace_rule` can only set `default_name`, not a name alias, so binds/rules target numeric IDs (1–5), never `"work"`-style names (names create extra workspaces). Names exist for waybar's icon map only.
- `hl.dsp.pass({ window = "class:<regex>" })`; `hl.dsp.window.close()` / `.kill()`; `hl.dsp.exit()` takes no args.
- Modules load via `require("lua.<name>")` relative to the config dir.
- API reference: stubs at `/usr/share/hypr/stubs/hl.meta.lua`, sample at `/usr/share/hypr/hyprland.lua`, source at github.com/hyprwm/Hyprland (`src/config/lua/bindings/`). The wiki's Lua pages move around; prefer source.

## Workspace layout (intentional)
1 `work` Zen (profile kabaww-work, class `work-browser`) · 2 `code` kitty + tmux session `krokis_media_dev` (title `tmux-dev`) · 3 `edit` empty (dev-browser rule exists) · 4 `chill` Zen (profile kabaww-chill, class `chill-browser`) · 5 `comms` empty (user is refactoring comms clients). 1–5 persistent; 1 defaults to DP-3, 4 to HDMI-A-1. Workspace keys use `on_current_monitor = true` (pull workspace to the focused monitor) — runtime effect not yet confirmed.

## User preferences
- `kb_options = altwin:swap_alt_win`: the **physical Alt key is `SUPER`**. Mouse move/resize and workspace moves (`SUPER+SHIFT+N`) are driven with it.
- Does not want: lock-screen bind, keyboard resize binds, waybar-reload bind emphasis.
- Prefers Flameshot (built-in editor); Satty is the suggested Shottr-like alternative (not installed).
- Don't run untested dispatchers on the live session; verify offline first.

## Open items
- Waybar looks "off" after migration — not yet investigated.
- Commit the new config via `dotconf` once confirmed working after a fresh login (autostart + uwsm env untested at time of writing).
