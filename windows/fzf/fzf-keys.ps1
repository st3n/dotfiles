# Keybinding cheat sheet (Win + /). Mirrors windows\hyprland.ahk; type to search.
. "$PSScriptRoot\fzf-common.ps1"
@'
Win+Enter	terminal (WezTerm, WSL Ubuntu)
Win+Shift+Enter	file manager (yazi)
Win+D / Win+Space	app launcher
Win+Shift+D	file finder
Win+B	browser
Win+V	clipboard history (native)
Win+M	window switcher
Win+Shift+N	notification center
Win+Shift+Space	switch EN / UA layout
Win+/	this cheat sheet
Win+X	close window
Win+Shift+X	force kill window
Win+F	fullscreen (maximize)
Win+Shift+F	monocle (keep bar)
Win+G	toggle float
Win+C	center floating window
Win+Y	flip split (togglesplit)
Win+P	promote to main (pseudo)
Win+N	cycle focus to next window
Win+H/J/K/L	focus left/down/up/right
Win+Shift+H/J/K/L	move window
Win+Ctrl+H/J/K/L	swap window, keep focus
Win+;	resize mode: h/j/k/l, leave with Enter/Space/;/Esc
Win+Left drag	move window
Win+Right drag	resize window
Win+Wheel	previous / next workspace
Win+Q/W/E/R/T	workspace 1-5
Win+1..9	workspace 1-9
Win+Shift+Q..T / 1..9	move window to workspace
Win+U / Win+I	previous / next workspace
Win+Shift+U / I	move window to previous / next workspace
Win+, / Win+.	previous / next monitor
Win+Shift+, / .	move window to previous / next monitor
Win+O	last workspace
Win+S	toggle scratchpad
Win+Shift+S	send window to scratchpad
Win+A / Win+Shift+A	screenshot region
PrtSc	snipping tool
Win+Backspace	lock
Win+Shift+Backspace	power menu
Win+Z	reload komorebi + bar + keys
Win+Ctrl+Shift+X	quit komorebi
Ctrl+Shift+T / Q	terminal: new / close tab
Ctrl+Shift+Left / Right	terminal: previous / next tab
Ctrl+Shift+N	terminal: new window
Ctrl+Shift+L	terminal: new tab in Ubuntu (WSL) or PowerShell
'@ -split "`r?`n" | Where-Object { $_ } |
    ForEach-Object { $k, $d = $_ -split "`t"; '{0,-26}{1}' -f $k, $d } |
    fzf --prompt 'Keys ❯ ' --header 'type to search bindings' --no-sort | Out-Null
