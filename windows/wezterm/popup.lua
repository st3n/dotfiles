-- Floating fzf popups (komorebi floats class "fzf-popup"), like stow/bin/.local/bin/fzf-popup.
local wezterm = require 'wezterm'
local config = dofile(wezterm.config_dir .. '\\wezterm.lua')
config.window_background_opacity = 0.92
config.font_size = 13.0
config.window_padding = { left = 6, right = 6, top = 6, bottom = 6 }
config.initial_cols = 110
config.initial_rows = 30
config.enable_tab_bar = false
config.default_domain = 'local'   -- the fzf scripts are Windows PowerShell, not WSL
config.exit_behavior = 'Close'
config.window_close_confirmation = 'NeverPrompt'
return config
