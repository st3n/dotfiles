# File finder under $HOME. Enter = open with the default app, ctrl-y = open its folder in yazi.
. "$PSScriptRoot\fzf-common.ps1"
$out = fd --type f --hidden --follow --exclude .git --exclude node_modules --exclude .cache --exclude AppData `
        --exclude scoop --exclude '$Recycle.Bin' . $HOME |
    fzf --expect ctrl-y --scheme path --prompt 'File ❯ ' --header 'enter: open   ctrl-y: folder in yazi' `
        --preview 'bat --color=always --style=numbers --line-range=:200 {}' --preview-window 'right,55%,border-left'
if (-not $out) { exit }
$out = @($out)
$file = $out[-1]
if ($out.Count -lt 2 -or -not $file) { exit }
if ($out[0] -eq 'ctrl-y') {
    Start-Detached 'wezterm-gui.exe' @('start', '--domain', 'local', '--cwd', "`"$(Split-Path $file)`"", '--', 'yazi', "`"$file`"")
} else {
    Invoke-Item -LiteralPath $file
}
