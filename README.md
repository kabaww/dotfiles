# dotfiles

Personal dotfiles for two machines, tracked in one **bare git repo** (`~/.dotfiles`, work tree `$HOME`).

| Machine | OS | Desktop |
|---|---|---|
| **calisto** | Arch Linux | Hyprland (Lua config) + Waybar + Quickshell popups, run under uwsm |
| **ganymede** | macOS | yabai / aerospace + sketchybar + borders |

Cross-platform: zsh (oh-my-zsh + powerlevel10k), tmux, kitty, ghostty, Claude Code status line.

## Day to day

```sh
alias dotconf='/usr/bin/git --git-dir=$HOME/.dotfiles/ --work-tree=$HOME'   # already in .zshrc
dotconf status
dotconf add <file> && dotconf commit && dotconf push
```

`status.showUntrackedFiles` is `no`, so only tracked files show up. Add new files explicitly.

## Setting up a new machine

```sh
git clone --bare git@github.com:kabaww/dotfiles.git $HOME/.dotfiles
alias dotconf='/usr/bin/git --git-dir=$HOME/.dotfiles/ --work-tree=$HOME'
dotconf config status.showUntrackedFiles no
dotconf checkout        # if it complains about existing files, move them aside and retry
```

Then, per machine:

- **Both:** install oh-my-zsh + powerlevel10k, a Nerd Font (JetBrainsMono Nerd Font), and tmux plugins via TPM (`prefix + I`; plugins are not tracked).
- **calisto:** install Hyprland, waybar, quickshell, uwsm, dunst, copyq, blueman; run `waybar-style islands` once (it generates the gitignored `style.css`, `layout.jsonc` and `.style`); run `hl-check` after any Hyprland edit.
- **ganymede:** install yabai, sketchybar, borders, aerospace. Bar look: `sketchybar-style flat|floating|islands` (default islands) and `sketchybar-color teal|black` (default teal); the choices are kept in the gitignored `.config/sketchybar/.style` and `.color`.

## How the two machines share files

- `.zshrc` is common. It sources `.zshrc.arch` or `.zshrc.macos` by `uname`, then `.zshrc.local` (untracked: secrets and per-machine values).
- OS-specific configs sit side by side in the repo. Ones for apps that are not installed are simply inert.
- Machine-specific values inside a shared file: use an include or a `.local` override rather than editing the shared file per machine.

## Layout

| Path | What |
|---|---|
| `.config/hypr/` | Hyprland Lua config, split into `lua/*.lua`; see `.config/hypr/CLAUDE.md` (calisto only) |
| `.config/waybar/` | Two-bar Waybar with switchable styles |
| `.config/quickshell/` | QML popups: volume mixer, power menu, clipboard, Bluetooth |
| `.config/uwsm/` | Session environment variables |
| `.config/sketchybar/`, `yabai/`, `borders/`, `.aerospace.toml` | macOS desktop |
| `.config/tmux/`, `kitty/`, `ghostty/`, `dunst/` | Terminal and notifications |
| `.local/bin/` | Small helpers: `hl-check`, `waybar-style`, `sketchybar-style`, `sketchybar-color` |
| `.config/CLAUDE.md` | Repo-wide notes for Claude Code (kept out of `~` so it is not loaded in every project) |
| `.claude/statusline.sh` | Claude Code status line (add `statusLine` to `~/.claude/settings.json` to use it) |

## Not tracked on purpose

`.zshrc.local`, `.config/tmux/plugins/`, the generated `.config/waybar/style.css`, `layout.jsonc` and `.style` (all written by `waybar-style`), `.config/sketchybar/.style` and `.color` (written by `sketchybar-style` / `sketchybar-color`), `~/.gitconfig`.

## Known gap

The pre-commit hook that runs `hl-check` lives in `~/.dotfiles/hooks/`, which git does not sync. Recreate it on a new Linux machine (see `.config/hypr/CLAUDE.md`).
