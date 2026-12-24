# Power menu (Win + Shift + Backspace)
. "$PSScriptRoot\fzf-common.ps1"
$items = "$([char]0xf023)  Lock", "$([char]0xf08b)  Logout", "$([char]::ConvertFromUtf32(0xf0904))  Suspend",
         "$([char]0xf021)  Reboot", "$([char]0xf011)  Shutdown"
$sel = $items | fzf --prompt 'Power ❯ ' --no-info
switch -Wildcard ($sel) {
    '*Lock'     { schtasks.exe /run /tn '\HyprWin\Lock' *> $null }
    '*Logout'   { shutdown.exe /l }
    '*Suspend'  { Add-Type -AssemblyName System.Windows.Forms
                  [void][System.Windows.Forms.Application]::SetSuspendState('Suspend', $false, $false) }
    '*Reboot'   { shutdown.exe /r /t 0 }
    '*Shutdown' { shutdown.exe /s /t 0 }
}
