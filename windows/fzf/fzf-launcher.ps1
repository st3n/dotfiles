# Application launcher: every Start-menu app (Win32 + Store) in fzf. Enter = launch. No match: run the typed text as a command.
. "$PSScriptRoot\fzf-common.ps1"
$apps = (New-Object -ComObject Shell.Application).NameSpace('shell:AppsFolder').Items() |
    Where-Object { $_.Name -and $_.Path } |
    Sort-Object Name -Unique |
    ForEach-Object { "$($_.Name)`t$($_.Path)" }
$res = $apps | fzf --print-query --delimiter "`t" --with-nth 1 --prompt 'Run ❯ ' `
    --header 'enter: launch   (no match: run typed command)' `
    --preview 'echo {2}' --preview-window 'down,3,border-top'
if ($null -eq $res) { exit }
$res = @($res)
if ($res.Count -ge 2 -and $res[1]) {
    Start-Process "shell:AppsFolder\$(($res[1] -split "`t")[1])"
} elseif ($res[0]) {
    Start-Process -FilePath $env:ComSpec -ArgumentList '/c', "start `"`" $($res[0])" -WindowStyle Hidden
}
