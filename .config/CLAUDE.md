# Dotfiles repo (read this first)

> Lives in `~/.config` (not `~`) so it is not loaded in every project under `$HOME`. Paths below are relative to `$HOME`.

`$HOME` is the work tree of a **bare repo** at `~/.dotfiles`, shared by two machines:
- **calisto**: Arch Linux, Hyprland. Details in `.config/hypr/CLAUDE.md`.
- **ganymede**: macOS (yabai/aerospace/sketchybar/borders). Not configurable from calisto; do not assume Linux tools exist there.

Check which machine you are on (`uname -s`, `hostname`) before changing anything platform-specific.

## Git
- Use `git --git-dir=$HOME/.dotfiles --work-tree=$HOME` (alias `dotconf`). Plain `git` in `$HOME` does not work.
- `status.showUntrackedFiles=no`: new files must be `add`ed explicitly. Never `git add -A` / `add .` from `$HOME`.
- `git fetch` only updates `FETCH_HEAD` (no remote-tracking refs). Compare with `git ls-remote origin refs/heads/master` or `FETCH_HEAD`.
- Commit/push only when asked. Never force-push. Commits end with the Co-Authored-By line given by the harness.
- Pre-commit hook (`~/.dotfiles/hooks/pre-commit`, not synced) runs `hl-check` when `.config/hypr/` is staged.
- Don't commit `.zshrc.local`, `~/.gitconfig`, `.config/tmux/plugins/`, `.config/waybar/style.css`, `layout.jsonc`, `.style` (all ignored or untracked on purpose). Check `.zshrc` diffs: the user sometimes has unrelated local edits.

## Shared vs per-machine
- Shared: `.zshrc`, `.p10k.zsh`, tmux, kitty, ghostty, `.claude/statusline.sh`.
- `.zshrc` sources `.zshrc.arch` / `.zshrc.macos` by `uname`, then untracked `.zshrc.local`. Put OS-specific shell config in the matching file.
- Edits to shared files must work on both OSes (no Linux-only paths or macOS-only tools in them).

## Conventions
- Test changes without side effects (see the Hyprland notes for what is risky). Don't run untested dispatchers or power commands on the live session.
- Keep `README.md` (human setup) and the CLAUDE.md files in sync with real behavior; record verified gotchas, not guesses.
- The user can't be assumed to have given `sudo` rights to the agent: hand over package commands to run.
