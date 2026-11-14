# Dotfiles

Terminal environment for Ubuntu/Debian: zsh (oh-my-zsh + powerlevel10k), fzf, zoxide,
Neovim (LazyVim), tmux, kitty, yazi, herdr, git. Each folder in `stow/` is a
[GNU stow](https://www.gnu.org/software/stow/) package that mirrors `$HOME`.

## Install on a new machine

```sh
git clone <this-repo-url> ~/dotfiles && cd ~/dotfiles
./install.sh
exec zsh
```

Run it as your normal user (it uses `sudo` where needed). It is safe to re-run.
`install.sh` runs `scripts/main.sh`, which does, in order:

| Step | Script | What it does |
|---|---|---|
| 1 | `install_packages.sh` | apt packages, fzf, Neovim 0.11+ (`/opt`), yazi + glow (snap), lazygit, herdr, Nerd Font |
| 2 | `install_zsh_ohmyzsh.sh` | zsh, oh-my-zsh, default shell |
| 3 | `install_plugins.sh` | powerlevel10k and zsh plugins |
| 4 | `stow_dotfiles.sh` | creates XDG dirs, **moves conflicting files to `~/.dotfiles-backup/<timestamp>/`**, then stows |
| 5 | `post_install.sh` | `ya pkg install` (yazi plugins), `Lazy! sync` (Neovim), creates `~/.config/zsh/secrets.zsh` |
| 6-7 | `set_background.sh`, `setup_gnome.sh` | GNOME only, skipped elsewhere |

Afterwards: put API keys in `~/.config/zsh/secrets.zsh` (git-ignored, never committed),
select the *JetBrainsMono Nerd Font* in your terminal, and log out/in once so the new
default shell applies. tmux plugins install themselves on first `tmux` start.

Re-deploy only the links: `./scripts/stow_dotfiles.sh`. Dry run of one package:
`cd stow && stow -nvS -t ~ zsh`.

## Packages

`bash fzf git herdr kitty nvim tmux vscode yazi zsh` are deployed.
`gnome`, `terminator` are optional, `skhd`/`yabai` are macOS-only, and `ssh` is not
deployed (stale; never overwrites `~/.ssh/config`). Add a package by creating
`stow/<name>/<path relative to $HOME>` and listing it in `PACKAGES` in
`scripts/stow_dotfiles.sh`.

## Key bindings

| Key | Action |
|---|---|
| `z` + Tab | browse the zoxide database in fzf, then cd |
| Ctrl-P | find files under the current dir, insert path |
| Ctrl-F | search file contents (ripgrep), insert file |
| Ctrl-G | lazygit in the current dir |
| Ctrl-T / Ctrl-R / Alt-C | fzf files / history / cd |
| herdr: Ctrl-a, then h/j/k/l | move between panes (Ctrl-h/j/k/l stay free for Neovim) |
| herdr: Alt-b or Ctrl-a b | toggle the spaces + agents sidebar |

## Notes

- Prompt: time of each command stays on its line; duration shows only for commands >= 1 s.
- History ignores commands longer than 50 characters (`zshaddhistory` in `.zshrc`).
- fzf previews use `~/.config/fzf/preview.sh` (colored tree and `bat`).
