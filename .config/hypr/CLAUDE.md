# Hyprland config (baseline)

> **calisto (Arch Linux) only.** Repo-wide rules (bare repo, commits, shared vs per-machine files) are in `~/.config/CLAUDE.md`.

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
1 `work` kitty (class `work-term`) + Zen (profile kabaww-work, class `work-browser`) · 2 `code` kitty + tmux session `krokis_media_dev` (title `tmux-dev`) · 3 `edit` empty (dev-browser rule exists) · 4 `chill` kitty running spotify_player (class `spotify-player`) + Zen (profile kabaww-chill, class `chill-browser`) · 5 `comms` empty (user is refactoring comms clients). 1–5 persistent; 1 defaults to DP-3, 4 to HDMI-A-1. Workspace keys use `on_current_monitor = true` (pull workspace to the focused monitor) — runtime effect not yet confirmed.

## User preferences
- `kb_options = altwin:swap_alt_win`: the **physical Alt key is `SUPER`**. Mouse move/resize and workspace moves (`SUPER+SHIFT+N`) are driven with it.
- Does not want: lock-screen bind, keyboard resize binds, waybar-reload bind emphasis.
- Prefers Flameshot (built-in editor); Satty is the suggested Shottr-like alternative (not installed).
- Don't run untested dispatchers on the live session; verify offline first.

## Waybar (`~/.config/waybar/`)
- **Structure:** `config.jsonc` = two bars (full bar on DP-3, minimal bar on HDMI-A-1: logo/workspaces/window + clock). Both `include` `modules.jsonc` (all module definitions) and `layout.jsonc` (a symlink to `styles/layout-<style>.jsonc`: height/margin; generated and gitignored like `style.css`). Output names are hardcoded; update them if monitors change.
- **Styles:** `style.css` is GENERATED (`styles/base.css` + `styles/<style>.css`). It is gitignored (not tracked): on a fresh checkout run `waybar-style flat|floating|islands` once before starting Waybar. Switch with `scripts/waybar-style <flat|floating|islands>` (also restarts waybar). Edit `styles/*.css`, not `style.css`; the current style is in `.style` (also gitignored). After editing `base.css` re-run `waybar-style $(cat ~/.config/waybar/.style)`.
- **Hyprland coupling:** the `blur-waybar` layer rule uses `ignore_alpha = 0.3` so blur follows the rounded/transparent shapes (floating/islands).
- **Scripts:** `media.sh` (`watch` = one playerctl poll a second, run by the hidden `custom/media-watch` module; it rewrites per-module JSON in `$XDG_RUNTIME_DIR/waybar-media/` and sends signal 9 only on change; prev|play|next|title|artist just print that JSON; "now playing card": controls left, divider, fixed-width left-aligned text, progress line), `stat.sh` (cpu|gpu: dim "NAME usage%" over temp, class high/critical), `dnd.sh` (dunst status|toggle, waybar signal 8), `audio-output.sh` (cycle | set <sink>, no UI; used by middle-click and the mixer), `waybar-style`. Volume click -> `qs ipc call mixer toggle`; power button -> `qs ipc call power toggle` (see Quickshell).
- **Gotchas:**
  - Waybar `class` in JSON must be an array (`["playing","p35"]`); a space-separated string is treated as ONE class name and silently matches nothing. The media progress line is CSS `background-size` driven by classes `p0..p100` (step 5, generated into `styles/base.css`) set on `custom/media-artist` from `playerctl` position/`mpris:length`.
  - Media/stat/dnd scripts emit JSON via `jq` (titles can contain quotes/`&`); empty text hides a module, which is how media disappears with no player. Media modules use `"escape": true`.
  - Stat blocks are single modules with a two-line Pango format (`<span size="6144" alpha="65%">NAME</span>\nvalue`, `justify: center`). Do NOT go back to vertical `group/*` label+value stacks: GTK puts the label in the top half and value in the bottom half, so the block rides high.
  - Spacing is `margin: 0 5px` on module ids; never descendant selectors like `.modules-left *`. Island group backgrounds must not have their own margin/padding that survives when empty (the center `#media` pill is zero-width when no player). This includes nested groups: `#media-name` once carried the divider/padding and left an empty pill with nothing playing; that styling now sits on `#custom-media-title`/`#custom-media-artist`, which hide themselves.
  - `custom/power` glyph is `"\uf011"` (a literal private-use glyph gets lost when writing the file via heredoc).
  - `hypridle` honors the Wayland idle-inhibit protocol, which is what the `idle_inhibitor` module toggles.
- **Testing without side effects:** capture with `grim -g "0,0 1920x50" out.png` (DP-3) / `"1920,0 ..."` (HDMI-A-1); to see media states, launch waybar with a fake `playerctl` earlier on PATH. When killing test processes use PIDs, never `pkill -f` with a pattern that appears in your own command line.
- Startup log shows a harmless "Requested height: 30 is less than the minimum height: 48" warning.
- Restart after config (not CSS) changes: `pkill -x waybar; setsid -f uwsm app -- waybar`.

## Quickshell (`~/.config/quickshell/`) — popups, NOT the bar
rofi has been removed from the setup. Quickshell (QML) runs as a daemon (`uwsm app -- qs` in autostart) and draws four popups (mixer, power, clipboard, bluetooth), toggled over IPC from waybar:
- `Mixer.qml` — master volume, per-app volume sliders + mute, output switcher. `qs ipc call mixer toggle|open|close`.
- `PowerMenu.qml` — full-screen overlay: Lock/Logout/Suspend/Hibernate/Reboot/Shutdown (keys L E S H R P, arrows+Enter, Esc/click-outside closes; Logout/Reboot/Shutdown need a second press). `qs ipc call power toggle|open|close`.
- `ClipboardMenu.qml` — CopyQ history (last 40 text items via `quickshell/scripts/clip-list.sh`, i.e. `copyq eval`); click copies via `scripts/clip-select.sh` (row + text, so a shifted history still selects the right item) and closes (user pastes themselves). `qs ipc call clipboard toggle|open|close`. Images are skipped. Don't screenshot it: it shows the user's real clipboard.
- `BluetoothMenu.qml` — `Quickshell.Bluetooth`: adapter power switch, paired devices (connect/disconnect, battery), Scan button listing nearby unpaired devices; click one = pair, then trust + connect. Scanning stops when the popup closes. `qs ipc call bluetooth toggle|open|close`. Quickshell has no pairing agent: `blueman-applet` keeps running as the agent for PIN/confirm prompts.
- Waybar buttons: `custom/clipboard` (right-click: `copyq toggle`) and built-in `bluetooth` module (right-click: `blueman-manager`). Their tray icons are suppressed: CopyQ via `copyq config disable_tray true`, Blueman via `gsettings set org.blueman.general plugin-list "['!StatusNotifierItem']"` (blueman-applet launches `blueman-tray` itself, so killing it does not stick).
- `Theme.qml` (singleton: colours match waybar, Nerd Font glyph helper), `Slider.qml`, `shell.qml` (IpcHandlers). **Every component must be listed in `qmldir`** or it fails with "X is not a type".
- Quickshell live-reloads on save (a reload hides open popups). Run `qs` in a terminal to see load errors/logs; dev docs are the local types in `/usr/lib/qt6/qml/Quickshell/**/*.qmltypes` (authoritative for the installed version) and quickshell.org/docs/v0.3.2.
- Gotchas (verified): IPC function names must not be `show` (collides with the `qs ipc show` subcommand; use open/close/toggle). PipeWire playback streams report `isSink = true` like hardware sinks — filter apps on `properties["media.class"] === "Stream/Output/Audio"` and hardware outputs on `!isStream && isSink && audio`. `properties` and volume are only valid on nodes bound via `PwObjectTracker { objects: Pipewire.nodes.values }`. Glyphs above U+FFFF must be built with `String.fromCodePoint` (heredocs/JSON drop literal private-use glyphs). Popup debounce: the click that closes a popup via `HyprlandFocusGrab` is the same click on the waybar button, so `toggle()` ignores re-open within 300 ms of closing.
- Hyprland layer rule `blur-quickshell` (namespace `^qs-.*$`) blurs the popups. The power menu uses a dark tint (`Qt.rgba(0, 0.02, 0.035, 0.80)` in `PowerMenu.qml` (user asked for darker twice: 0.30 -> 0.62 -> 0.80)) over that blur, which the user chose ("soft blur, dark bg"). ~0.3 is light/see-through, ~0.55+ approaches solid black on this dark desktop, 1.0 is fully solid (rejected).
- Layer-rule regexes must match the WHOLE namespace string (`^qs-` does NOT match `qs-power`; use `^qs-.*$`). Waybar's layer namespace is the bar's `"name"` in `config.jsonc` (`main` / `secondary`), not `waybar`; the `blur-waybar` rule matches those names. Check namespaces with `hyprctl layers` while a surface is open.
- The Arch package was built against Qt 6.12.0 while the system is 6.12.1 (quickshell warns "likely to cause crashes"). Not migrating the bar to Quickshell until it is rebuilt; Waybar stays the bar.
- Never test the power menu by sending keys/clicks while it is open: they run real `systemctl` actions. Only test open/close over IPC.

## Open items
- Untested (written on ganymede, 2026-12-12): `Super+J` togglesplit, the `move` rules (`monitor_w*0.5 0`), startup kitty `work-term` (ws1) and `spotify-player` (ws4), the signal-driven media modules (`media.sh watch`), `clip-select.sh`, Logout confirm. Run `hl-check`, then check `hyprctl configerrors` after login.
- User still has to uninstall rofi (needs sudo): `sudo pacman -Rns rofi rofi-calc`, then delete `~/.config/rofi` and `~/.config/rofi.kabaww`.
- Untested interactions (need a human): Esc / click-outside to close the mixer, clicking an output to switch, and the power menu's keys and mouse.
- `scripts/initial-focus.sh` forces DP-3 -> workspace 1 and HDMI-A-1 -> workspace 4 at login (Hyprland otherwise leaves HDMI-A-1 on an auto-created empty workspace). Verify it on next fresh login.
