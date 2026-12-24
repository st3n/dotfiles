-- WezTerm on Windows, mirroring stow/kitty/.config/kitty/kitty.conf (kitty has no Windows build).
local wezterm = require 'wezterm'
local act = wezterm.action
local config = wezterm.config_builder()

local pwsh = { os.getenv('LOCALAPPDATA') .. '\\Microsoft\\WindowsApps\\pwsh.exe', '-NoLogo' }
config.default_prog = pwsh
config.launch_menu = { { label = 'PowerShell', args = pwsh, domain = { DomainName = 'local' } } }

-- Daily development happens in WSL: new windows/tabs open Ubuntu in its home dir when it is installed.
config.wsl_domains = wezterm.default_wsl_domains()
for _, d in ipairs(config.wsl_domains) do
  d.default_cwd = '~'
  if d.distribution == 'Ubuntu' then config.default_domain = d.name end
end
config.color_scheme = 'Catppuccin Mocha'
config.font = wezterm.font_with_fallback { 'JetBrainsMono Nerd Font', 'Segoe UI Emoji' }
config.font_size = 12.0
config.window_background_opacity = 0.8
config.win32_system_backdrop = 'Acrylic'   -- blur behind the terminal, like Hyprland's
config.window_decorations = 'RESIZE'       -- no title bar (kitty: hide_window_decorations yes)
config.window_padding = { left = 4, right = 4, top = 4, bottom = 4 }
config.default_cursor_style = 'SteadyBlock'
config.colors = { cursor_bg = '#e9f2b6', cursor_border = '#e9f2b6' }
config.scrollback_lines = 5000
config.audible_bell = 'Disabled'
config.window_close_confirmation = 'NeverPrompt'
config.check_for_updates = false

-- Tab bar at the bottom, as in kitty
config.use_fancy_tab_bar = false
config.tab_bar_at_bottom = true
config.hide_tab_bar_if_only_one_tab = true

-- kitty keys
config.keys = {
  { key = 'n', mods = 'CTRL|SHIFT', action = act.SpawnWindow },
  { key = 't', mods = 'CTRL|SHIFT', action = act.SpawnTab 'CurrentPaneDomain' },
  { key = 'q', mods = 'CTRL|SHIFT', action = act.CloseCurrentTab { confirm = false } },
  { key = 'RightArrow', mods = 'CTRL|SHIFT', action = act.ActivateTabRelative(1) },
  { key = 'LeftArrow', mods = 'CTRL|SHIFT', action = act.ActivateTabRelative(-1) },
  { key = ']', mods = 'CTRL|SHIFT', action = act.ActivatePaneDirection 'Next' },
  { key = '[', mods = 'CTRL|SHIFT', action = act.ActivatePaneDirection 'Prev' },
  { key = 'Enter', mods = 'CTRL|SHIFT', action = act.SplitHorizontal { domain = 'CurrentPaneDomain' } },
  -- pick Ubuntu / PowerShell (local) for a new tab
  { key = 'l', mods = 'CTRL|SHIFT', action = act.ShowLauncherArgs { flags = 'FUZZY|DOMAINS|LAUNCH_MENU_ITEMS' } },
}

return config
