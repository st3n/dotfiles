# Dotfiles

Terminal environment for Ubuntu/Debian: zsh (oh-my-zsh + powerlevel10k), fzf, zoxide,
Neovim (LazyVim), tmux, kitty, yazi, herdr, git, plus a **Hyprland** desktop
(Catppuccin Mocha, fzf-driven popups, NVIDIA) tuned for a Charybdis Mini keyboard.
Each folder in `stow/` is a [GNU stow](https://www.gnu.org/software/stow/) package that mirrors `$HOME`.

## VS Code and numerical Python

Run `bash ~/dotfiles/scripts/setup_vscode.sh` as your normal user. It installs the
current stable VS Code from Microsoft's signed APT repository, removes conflicting
default configs from the active location (backing them up), then uses GNU Stow to
deploy settings, keybindings and the extension list from dotfiles, and installs
Python, Pylance, Python Debugger, Black and Jupyter extensions. Re-run it to restore
extensions on another laptop. Upgrade with
`sudo apt update && sudo apt install --only-upgrade code`, or your usual APT upgrades.
APT fits Ubuntu's package management; npm is not a VS Code desktop installer.
Avoid keeping both Snap and APT copies installed.

Miniforge is expected at `~/miniforge3`, with `numlab` as the default Python
interpreter. Existing workspace interpreter selections take precedence. Use
**Python: Select Interpreter** to choose another environment. For `.ipynb` files,
use **Select Kernel > Python Environments** and select `numlab` or `pydata`.
The VS Code Jupyter extension provides notebook editing; a separate JupyterLab
server is not needed for local notebooks. Each selected environment needs
`ipykernel`; if absent, run `conda install -n ENV_NAME ipykernel`.
For Python scripts, `# %%` marks cells that run in the Interactive Window.
Settings changes through the symlink are reflected in this repo; Git sharing
still requires your normal commit/push workflow (not automatic cloud sync).

## yazi data previews

CSV/TSV open as aligned, coloured column tables (`yazi-table`, stdlib only);
`.npy` / `.npz` / `.parquet` show shape, dtype and stats (`yazi-npy`); `.ipynb`
renders via `nbpreview`. Run `scripts/setup_pydata.sh` once to create the
`pydata` conda env (numpy, pandas, pyarrow, rich) these use.
Keys: `l`/Enter smart-enter, `f` jump-to-char, `F` smart filter, `cm` chmod,
`Alt+d` diff, `M` maximise the preview (more columns).

## Provision a brand-new laptop from your old machine (one script)

`scripts/provision_laptop.sh` runs on the **old** machine and sets the new one up over SSH:
SSH keys, this repo, `install.sh`, Claude Code + Codex (binaries, settings, keys), and the Chrome
profile including the key that decrypts its cookies/passwords.

```sh
# 1. on the new laptop's own console, once (Ubuntu):
sudo apt install -y openssh-server && sudo systemctl enable --now ssh
echo 'USER ALL=(ALL) NOPASSWD:ALL' | sudo tee /etc/sudoers.d/99-setup-tmp && sudo chmod 440 /etc/sudoers.d/99-setup-tmp   # temporary

# 2. on the old machine (close Chrome first):
scripts/provision_laptop.sh USER@HOST            # keys sshkeys dotfiles install ai chrome
# 3. reboot the laptop (NVIDIA modules), log in via GDM > gear icon > Hyprland, then:
scripts/provision_laptop.sh USER@HOST chrome-key # Chrome login key -> laptop keyring
scripts/provision_laptop.sh USER@HOST finish     # removes the temporary sudo rule
```

Any step can be run alone (`sshkeys`, `dotfiles`, `install`, `ai`, `chrome`, ...), and
`... check` prints a read-only status report. Set `KEY=~/.ssh/other_key` to choose the SSH key.
Secrets are streamed over SSH and never printed or stored in the repo.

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
| 2 | `install_zsh_ohmyzsh.sh` | zsh, oh-my-zsh, default shell (`sudo chsh`, no prompt) |
| 3 | `install_plugins.sh` | powerlevel10k and zsh plugins |
| 3b | `install_hyprland.sh` | Hyprland stack, **NVIDIA open driver** + early KMS + udev GPU names, Google Chrome |
| 4 | `stow_dotfiles.sh` | creates XDG dirs, **moves conflicting files to `~/.dotfiles-backup/<timestamp>/`**, then stows |
| 5 | `post_install.sh` | `ya pkg install` (yazi plugins), `Lazy! sync` (Neovim), creates `~/.config/zsh/secrets.zsh` |
| 6 | `setup_hyprland_theme.sh` | dark GTK theme + Papirus icons (needs a session bus, otherwise skipped) |
| 7-8 | `set_background.sh`, `setup_gnome.sh` | GNOME only, non-fatal |

Afterwards: put API keys in `~/.config/zsh/secrets.zsh` (git-ignored, never committed),
select the *JetBrainsMono Nerd Font* in your terminal, and log out/in once so the new
default shell applies. tmux plugins install themselves on first `tmux` start.

Re-deploy only the links: `./scripts/stow_dotfiles.sh`. Dry run of one package:
`cd stow && stow -nvS -t ~ zsh`.

## Hyprland desktop

Catppuccin Mocha everywhere: Hyprland, hyprlock (lock screen), hypridle, hyprpaper (generated
wallpaper, `scripts/gen_wallpaper.sh`), Waybar, swaync (notification center), kitty, fzf.
Search UIs are all **fzf** in a floating kitty (`stow/bin/.local/bin/fzf-*`): app launcher,
window switcher, clipboard history (cliphist), file finder, live keybinding cheat sheet, power menu.
Log in through GDM: gear icon, **Hyprland**.

### Keybindings (for the Charybdis Mini, see next section)

`Super` is on both outer top corner keys. Hold the Super on the **opposite hand** of the key you press.

| Keys | Action |
|---|---|
| Super + Enter | kitty (Super + Shift + Enter: yazi) |
| Super + D / Space | app launcher (fzf) |
| Super + V | clipboard history (fzf) |
| Super + M | window switcher (fzf) |
| Super + Shift + D | file finder (fzf) |
| Super + / | keybinding cheat sheet (fzf) |
| Super + Shift + Backspace | power menu (fzf) |
| Super + Backspace | lock |
| Super + H/J/K/L | focus (+ Shift: move window, + Ctrl: swap) |
| Super + Q/W/E/R/T | workspaces 1-5 (+ Shift: move window there); Super + 1-9 on layer 1 |
| Super + U / I | previous / next workspace |
| Super + X / F / G / C | close / fullscreen / float / center |
| Super + ; | resize mode (H/J/K/L, leave with Enter/Space/;) |
| Super + S | scratchpad |
| Super + A (+ Shift) / PrtSc | screenshot region to clipboard (to file); see Charybdis section for the thumb chord |
| Super + Shift + N | notification center |
| Super + B | Chrome |
| Super + Ctrl + Shift + X | quit Hyprland |

### NVIDIA notes (hybrid AMD + RTX laptop)

Follows <https://wiki.hypr.land/0.45.0/Nvidia/>. Things that bit us:

- Blackwell GPUs (RTX 50xx) need the **open kernel modules** (`nvidia-driver-NNN-open`); the closed
  `nvidia-driver-580` reports "No devices were found". Userspace is still NVIDIA's proprietary stack.
- Early KMS (`options nvidia_drm modeset=1 fbdev=1` plus the four nvidia modules in
  `/etc/initramfs-tools/modules`) is **opt-in**: `NVIDIA_EARLY_KMS=1 scripts/install_hyprland.sh`.
  On the Intel + RTX laptop it doubled the initrd (92 -> 183 MB) and kernel 7.0.0-44 failed to boot.
  The driver package already ships `modeset=1`. If you enable it, check the initrd size.
- **Do not** `apt install libnvidia-egl-gbm1` on Ubuntu: it conflicts with `libnvidia-gl-NNN`
  (which already ships the GBM backend) and apt silently *removes the driver*.
- `AQ_DRM_DEVICES` is colon-separated, but PCI by-path names contain colons, so udev creates
  `/dev/dri/nvidia-gpu` and `/dev/dri/igpu` (`install_hyprland.sh`). The GPU order and the NVIDIA
  GBM/GLX env vars are per machine, in the git-ignored `~/.config/hypr/machine.conf`:
  AMD iGPU laptop -> NVIDIA renders first (env vars set); Intel iGPU laptop -> Intel renders, NVIDIA
  is for offload (NVIDIA-first with Intel scanout showed no frames).
- Chrome must render on the same GPU as the compositor. Flags live in the `$browser` bind and in
  `stow/chrome/.local/share/applications/google-chrome.desktop` (Google's package ignores
  `chrome-flags.conf`). A crashed GPU process shows up as `use-gl=disabled` / `gpu-recent-crash-count>0`
  in `pgrep -af type=gpu-process`; kill stale Chrome with `pkill -x chrome` (not `-f google-chrome`).

### Recovery scripts (`~/.local/bin`)

| Command | Use |
|---|---|
| `hypr-recover` | full in-place recovery, bound to **Super + Z** (also runs on lid-open and after resume): reload, reset stuck submap, closed-lid panel off, repaint, restart waybar, start hyprpaper/swaync/hypridle/hypr-rules if dead. `hypr-recover unlock` releases a hung hyprlock |
| `hypr-reload` | alias of `hypr-recover` (used by the lid-open bind) |
| `hypr-rules` | event daemon (exec-once) that moves VS Code to workspace 5 once its class is known (Electron sets it late, so the static rule alone was flaky) |
| `hypr-bar [name...]` | restart waybar (default), swaync, hyprpaper or hypridle |
| `hypr-kill [pick]` | `kill -9` the focused (or picked) frozen window; bound to **Super + Shift + X** |
| `hypr-diag` | print monitors, workspaces, windows, lid state and recent log errors |
| `rescue [lock\|unlock]` | from a TTY: asks the running Hyprland to run `hypr-recover`; `rescue lock` restarts a crashed or hung lock screen, `rescue unlock` unlocks without the password (see below) |

The panel is disabled on every config reload while the lid is closed and an external monitor is attached
(an `exec =` line in `hyprland.conf`) and before suspend when another monitor is attached (`hypridle.conf`);
`hypr-lid-hotplug` turns it back on if the last external monitor goes away; VS Code always opens on workspace 5 (Super + T). Workspaces 1-5 are persistent Hyprland workspace rules (not waybar `persistent-workspaces`, which drew 5 dots per monitor).

**Black DisplayPort screen after suspend.** If the monitor stays black even though DPMS reports it is on,
run `touch ~/.config/hypr-cycle-dpms` on that machine only. On system resume, `hypr-recover resume` waits
2 seconds, turns the displays off for 4 seconds, then turns them on and runs the usual quiet recovery.
Remove the file to restore the normal wake sequence. Waking an idle screen does not trigger this cycle.

**Rescue flow when the GUI is glitched or frozen**

1. Try in place first: `Super + Shift + X` kills a frozen window; `hypr-recover` fixes stale frames / a dead bar.
2. Otherwise switch to a text console with the **TTY3** macro (Ctrl+Alt+F3) and log in.
3. Run `rescue` (wraps `hyprctl --instance 0 dispatch exec hypr-recover`).
4. Return with the **GUI** macro (Ctrl+Alt+F2); the graphical session lives on VT2.

**Lock screen crashed or hung** (Hyprland's "lockscreen app died" screen, or a frozen lock screen). The session stays
locked. Works with the laptop keyboard alone:

1. `Super + Ctrl + Backspace` restarts hyprlock; type the password as usual. Closing and reopening the lid also
   brings back a crashed (not hung) one.
2. If the bind does nothing: `Ctrl + Alt + F3` (add `Fn` if the F keys default to media keys), log in, then
   `rescue lock` and return with `Ctrl + Alt + F2`, or `rescue unlock` to skip the lock screen.

**hyprlock on Ubuntu 26.04 + NVIDIA.** The packaged 0.9.2 rebuilds its GPU context when every monitor is gone (for
example the external monitor goes away around suspend with the lid closed) and aborts if the GPU is not ready. `system/hyprlock/`
builds 0.9.6 into `/usr/local/bin`. Install with `sudo system/hyprlock/install.sh`, undo with `--remove` (also do
that once the distro ships 0.9.6 or newer).

**Text consoles on a hybrid GPU.** The AMD iGPU owns `fb0` and drives only the laptop panel, while the external
monitor hangs off the NVIDIA GPU, so with the lid closed a TTY used to draw on the dark panel and the monitor
kept a frozen frame. `system/tty-fb/` fixes that by driver name, not fb number: `tty-fb-map` maps VT3-6 to the
NVIDIA framebuffer when an external monitor is connected on it, else back to AMD. It runs at boot and on every DRM
hotplug (systemd unit + udev rule). Install once with `sudo system/tty-fb/install.sh`; check with
`journalctl -u tty-fb-map`. Do not also set `fbcon=map:N` in GRUB. It would fight this mapping.

**Crash report at boot.** `system/boot-crash-report/` logs how the previous boot ended (GPU Xid, suspend that never
resumed, unclean shutdown) and which programs crashed during it (from `/var/crash`) to
`/var/log/boot-crash-report.log`, and notifies the desktop if there is anything to report. Install
with `sudo system/boot-crash-report/install.sh`, undo with `--remove`. Run `boot-crash-report -3` to inspect an older boot.

## Hyprland-style Windows 11 (`windows/`)

The same Super-key workflow on Windows:

- [komorebi](https://github.com/LGUG2Z/komorebi) handles BSP tiling, borders, animations, the wallpaper and the bar.
- masir gives focus-follows-mouse.
- `hyprland.ahk` (AutoHotkey v2) holds every bind from `hyprland.conf`.
- WezTerm stands in for kitty, which has no Windows build.
- The `fzf-*` popups are ported to PowerShell (`windows/fzf/`). They open in a floating WezTerm with class `fzf-popup`.

Everything uses Catppuccin Mocha. Install or update from an elevated PowerShell (works over SSH too, the desktop part
is handed to the logged-in session):

```powershell
powershell -ExecutionPolicy Bypass -File windows\install.ps1
```

`install.ps1` does the following:

- Installs komorebi, masir, AutoHotkey, the JetBrainsMono Nerd Font, WezTerm, PowerShell 7, fzf, fd, bat, yazi and WSL through winget, plus the Ubuntu distro.
- Copies the configs:
  - `%USERPROFILE%\.config\komorebi`
  - `%USERPROFILE%\.config\wezterm`
  - `%USERPROFILE%\.config\hypr-windows`
- Changes these Windows settings:
  - Frees Win+L with `DisableLockWorkstation`. Win+Backspace locks through the elevated `\HyprWin\Lock` task.
  - Auto-hides the taskbar.
  - Disables PowerToys FancyZones.
- Adds both programs to autostart.

The bindings are the same as in the Hyprland section; Win+/ shows them all. Differences from Linux:

- Win+V uses Windows' own clipboard history.
- Win+Y flips the layout and Win+P promotes the window to the main area.
- Win+right-drag on a tiled window resizes it in komorebi steps when you release the button.
- The binds don't fire while an elevated (admin) window has focus.

Win+Z restarts komorebi and the bar, like Super+Z restarts waybar on Linux. The bar also comes back by itself within
5 s if it ever exits.

For daily development, WezTerm opens WSL Ubuntu by default (`install.ps1` installs WSL; reboot once, then run
`wsl -d Ubuntu` to create your Linux user). Ctrl+Shift+L picks Ubuntu or PowerShell for a new tab; the fzf popups and
yazi always run on the Windows side.

## Charybdis Mini keyboard

The VIA layout is `stow/charybdis/.config/charybdis/layout.json` (load it in VIA > Save + Load).
`kbmap` draws it in the terminal: `kbmap` (all layers), `kbmap 1` (one layer), `kbmap | less -R`.

```
 BASE      Super    Q  W  E  R  T      Y  U  I  O  P   Super
          Ctrl/Esc  A  S  D  F  G      H  J  K  L  ;  Alt/Tab
           Shift   Z* X  C  V  B      N  M  ,  .  /*  Shift
   thumbs:  Layer1  Backspace  Space        Enter  Layer2      (Z and / hold = mouse layer)
```

Layer 1 (hold left thumb): numbers, ``- = [ ] \ ' ` ``, plus **dev macros** on the left hand. Layer 2 (hold
right thumb): arrows, Home/End/PgUp/PgDn, media, brightness, Alt+F4 / TTY3 / GUI macros, and the
**screenshot key**. Layer 3 (hold Z or /): mouse buttons, DPI/sniper/scroll, F1-F12, Reset.
Super/Ctrl/Alt/Shift pass through every layer. Tap-hold keys (`Ctrl/Esc`, `Alt/Tab`): hold a touch
longer if a fast chord types Esc/Tab instead.

**Screenshot**: hold the right-thumb layer key (L2) and tap the left-thumb Space key: a two-thumb chord, no
finger travel. `PrtSc` = region to clipboard; with Shift = region to file (`~/Pictures/Screenshots`);
with Ctrl = full screen to clipboard; Ctrl+Shift = full screen to file (`stow/bin/.local/bin/screenshot`).

**Dev macros** (layer 1, left hand; hold the left-thumb key and tap). Chosen because a shell alias cannot do
them: awkward shifted symbols and key-driven sequences. Typing whole commands (`git status`, `make`) is
better done with shell aliases than with firmware macros, and never store secrets in macros.

| Key (on L1) | Macro |
|---|---|
| G | `::` (Rust / C++ paths) |
| R | `->` (Rust / C) |
| E | `=>` (Rust match, JS) |
| V | `:=` (Go) |
| C | Ctrl+C, then Up + Enter: stop and re-run the last command |
| X | `sudo !!` + Enter: re-run the last command as root |
| B | Esc, `:w`, Enter: save in vim/nvim |

Layer 2 (left hand, top row): Alt+F4, **TTY3** (Ctrl+Alt+F3, rescue console) and **GUI** (Ctrl+Alt+F2, back to the
graphical session, which lives on VT2 under GDM). From a TTY run `rescue`.
Terminal copy/paste/zoom macros were removed.

### Applying a layout without the VIA app

VIA's raw-HID protocol is simple; the layout was written to the keyboard directly and read back for
verification (0 mismatches). To go the usual way instead, load `layout.json` in VIA (Save + Load).

## herdr

Same logic as Hyprland, one level deeper: Hyprland owns `Super + key` (windows/workspaces), herdr owns
**`Super + Alt + the same key`** (panes/tabs). Physically: left Super corner key + hold the `Alt/Tab` key
(right pinky) + any letter. The `ctrl+b` prefix still works as a fallback. Theme is Catppuccin Mocha.

| Keys | Action | Hyprland twin |
|---|---|---|
| Super + Alt + H/J/K/L | focus pane | Super + H/J/K/L |
| Super + Alt + U / I | previous / next tab | Super + U / I |
| Super + Alt + Enter | new tab | Super + Enter |
| Super + Alt + X / F | close pane / zoom | Super + X / F |
| Super + Alt + V / S | split side-by-side / stacked | |
| Super + Alt + N | cycle panes | Super + N |
| Super + Alt + R | resize mode (h/j/k/l, Enter to leave) | Super + ; |
| Super + Alt + W / B | workspace picker / sidebar | |
| Super + Alt + 1-9 | switch tab (digits are on keyboard layer 1) | |

Validate edits with `herdr config check`, apply with `herdr server reload-config`.

## AI tools

`provision_laptop.sh ... ai` copies Claude Code (current version only), Codex, their settings, hooks,
plugins, rules and `~/.config/zsh/secrets.zsh` (holds `LITELLM_API_KEY`), rewriting `$HOME` paths.
Transcripts and caches are not copied.

## Packages

`bash bin charybdis chrome fzf git herdr hypr kitty nvim swaync tmux vscode waybar yazi zsh` are deployed.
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
| herdr: Ctrl-b, then h/j/k/l | move between panes (Ctrl-h/j/k/l stay free for Neovim) |
| herdr: Super+Alt+b or Ctrl-b, then b | toggle the spaces + agents sidebar |

## Notes

- Prompt: time of each command stays on its line; duration shows only for commands >= 1 s.
- History ignores commands longer than 50 characters (`zshaddhistory` in `.zshrc`).
- fzf previews use `~/.config/fzf/preview.sh` (colored tree and `bat`).
