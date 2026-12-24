# Window switcher across all komorebi workspaces. Enter = jump to the workspace and focus the window.
. "$PSScriptRoot\fzf-common.ps1"
$state = komorebic state | ConvertFrom-Json
$rows = foreach ($m in 0..($state.monitors.elements.Count - 1)) {
    $mon = $state.monitors.elements[$m]
    foreach ($w in 0..($mon.workspaces.elements.Count - 1)) {
        $ws = $mon.workspaces.elements[$w]
        $wins = @($ws.containers.elements | ForEach-Object { $_.windows.elements })
        $wins += @($ws.floating_windows.elements)
        if ($ws.monocle_container) { $wins += @($ws.monocle_container.windows.elements) }
        if ($ws.maximized_window) { $wins += $ws.maximized_window }
        foreach ($win in $wins | Where-Object { $_ }) {
            $exe = $win.exe -replace '\.exe$'
            "{0,-8}`t{1,-18}`t{2}`t{3}`t{4}`t{5}" -f $ws.name, $exe, $win.title, $win.hwnd, $m, $w
        }
    }
}
$sel = $rows | fzf --delimiter "`t" --with-nth '1..3' --prompt 'Window ❯ ' --header 'workspace  app  title'
if (-not $sel) { exit }
$f = $sel -split "`t"
komorebic focus-monitor-workspace $f[4] $f[5] *> $null
Start-Sleep -Milliseconds 150
Set-Foreground $f[3]
