# Hyprland-style desktop on Windows 11: komorebi (tiling + borders + bar), masir (focus follows mouse),
# AutoHotkey (the Hyprland keybinds), WezTerm (kitty stand-in) + fzf popups, Catppuccin Mocha. Safe to re-run.
#   powershell -ExecutionPolicy Bypass -File install.ps1
# Run as an administrator, either at the desktop or over SSH (the desktop part is then handed to the
# logged-in session through a one-off scheduled task).
param([switch]$InSession)
$ErrorActionPreference = 'Stop'
$src = $PSScriptRoot
$cfg = Join-Path $env:USERPROFILE '.config\komorebi'
$hypr = Join-Path $env:USERPROFILE '.config\hypr-windows'
$ahk = Join-Path $env:ProgramFiles 'AutoHotkey\v2\AutoHotkey64.exe'
$komorebic = Join-Path $env:ProgramFiles 'komorebi\bin\komorebic.exe'
$startup = [Environment]::GetFolderPath('Startup')
$powertoys = @("$env:LOCALAPPDATA\PowerToys\PowerToys.exe", "$env:ProgramFiles\PowerToys\PowerToys.exe") |
    Where-Object { Test-Path $_ } | Select-Object -First 1

function Start-Desktop {
    $ErrorActionPreference = 'Continue'
    $env:KOMOREBI_CONFIG_HOME = $cfg
    $env:Path += ";$env:ProgramFiles\komorebi\bin;$env:ProgramFiles\masir\bin"

    # FancyZones fights the tiling manager; PowerToys rewrites settings.json on exit, so stop it first.
    $pt = "$env:LOCALAPPDATA\Microsoft\PowerToys\settings.json"
    if ($powertoys -and (Test-Path $pt)) {
        Get-Process PowerToys* -ErrorAction SilentlyContinue | Stop-Process -Force
        Start-Sleep -Seconds 2
        $json = Get-Content $pt -Raw | ConvertFrom-Json
        $json.enabled.FancyZones = $false
        $json | ConvertTo-Json -Depth 20 -Compress | Set-Content $pt -Encoding UTF8
        Start-Process $powertoys
    }

    # Explorer re-reads the taskbar auto-hide flag and the new user environment on restart.
    Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
    Start-Sleep -Seconds 3
    if (-not (Get-Process explorer -ErrorAction SilentlyContinue)) { Start-Process explorer.exe }
    Start-Sleep -Seconds 3

    & $komorebic stop --bar --masir *> $null
    Get-Process AutoHotkey* -ErrorAction SilentlyContinue | Stop-Process -Force
    & $komorebic start --bar --masir
    Start-Process $ahk "`"$hypr\hyprland.ahk`""
}

if ($InSession) { Start-Desktop; return }

Write-Host '==> packages'
$packages = 'LGUG2Z.komorebi', 'LGUG2Z.masir', 'AutoHotkey.AutoHotkey', 'DEVCOM.JetBrainsMonoNerdFont',
    'wez.wezterm', 'Microsoft.PowerShell', 'junegunn.fzf', 'sharkdp.fd', 'sharkdp.bat', 'sxyazi.yazi', 'Microsoft.WSL'
foreach ($id in $packages) {
    winget list --id $id -e --accept-source-agreements *> $null
    if ($LASTEXITCODE -ne 0) {
        winget install --id $id -e --source winget --accept-package-agreements --accept-source-agreements --disable-interactivity -h
    }
}

# Ubuntu for daily development (WezTerm opens it by default); the first install needs a reboot.
$wsl = "$env:ProgramFiles\WSL\wsl.exe"
if ((Test-Path $wsl) -and -not ((& $wsl -l -q) -replace "`0" -match '^Ubuntu')) {
    & $wsl --install -d Ubuntu --no-launch
}

Write-Host '==> config files'
$wez = Join-Path $env:USERPROFILE '.config\wezterm'
New-Item -ItemType Directory -Force $cfg, $hypr, "$hypr\fzf", $wez | Out-Null
Copy-Item "$src\komorebi\komorebi.json", "$src\komorebi\komorebi.bar.json" $cfg -Force
Copy-Item "$src\hyprland.ahk", "$src\lock.ps1", "$src\install.ps1" $hypr -Force
Copy-Item "$src\fzf\*.ps1" "$hypr\fzf" -Force
Copy-Item "$src\wezterm\*.lua" $wez -Force
$wallpaper = Join-Path $src '..\stow\hypr\.config\hypr\wallpaper.jpg'
if (-not (Test-Path $wallpaper)) { $wallpaper = Join-Path $src 'wallpaper.jpg' }
Copy-Item $wallpaper "$cfg\wallpaper.jpg" -Force
[Environment]::SetEnvironmentVariable('KOMOREBI_CONFIG_HOME', $cfg, 'User')
$env:KOMOREBI_CONFIG_HOME = $cfg
if (-not (Test-Path "$cfg\applications.json")) { & $komorebic fetch-asc }

Write-Host '==> system settings'
Set-ItemProperty HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem LongPathsEnabled 1 -Type DWord
# Free Win + L for "focus right"; Win + Backspace still locks through the task below.
$policy = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\System'
New-Item -Force $policy -ErrorAction SilentlyContinue | Out-Null
Set-ItemProperty $policy DisableLockWorkstation 1 -Type DWord
# Taskbar auto-hide (the komorebi bar replaces it): byte 8 of StuckRects3 = 3.
$sr = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StuckRects3'
$bytes = (Get-ItemProperty $sr).Settings
$bytes[8] = 3
Set-ItemProperty $sr Settings $bytes

Write-Host '==> lock task + autostart'
$me = [Security.Principal.WindowsIdentity]::GetCurrent().Name
$principal = New-ScheduledTaskPrincipal -UserId $me -LogonType Interactive -RunLevel Highest
$lock = New-ScheduledTaskAction -Execute 'conhost.exe' `
    -Argument "--headless powershell.exe -NoProfile -ExecutionPolicy Bypass -File `"$hypr\lock.ps1`""
Register-ScheduledTask -TaskPath '\HyprWin\' -TaskName 'Lock' -Action $lock -Principal $principal -Force | Out-Null
& $komorebic enable-autostart --bar --masir
$shell = New-Object -ComObject WScript.Shell
$lnk = $shell.CreateShortcut("$startup\hyprland-keys.lnk")
$lnk.TargetPath = $ahk
$lnk.Arguments = "`"$hypr\hyprland.ahk`""
$lnk.WorkingDirectory = $hypr
$lnk.Save()

Write-Host '==> starting on the desktop'
# Always via a non-elevated interactive task, so it also works from an elevated console or SSH.
$run = New-ScheduledTaskAction -Execute 'powershell.exe' `
    -Argument "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$hypr\install.ps1`" -InSession"
# Not elevated: explorer, komorebi and everything AutoHotkey launches must run as the normal user.
$desktop = New-ScheduledTaskPrincipal -UserId $me -LogonType Interactive -RunLevel Limited
Register-ScheduledTask -TaskPath '\HyprWin\' -TaskName 'Apply' -Action $run -Principal $desktop -Force | Out-Null
Start-ScheduledTask -TaskPath '\HyprWin\' -TaskName 'Apply'
do { Start-Sleep -Seconds 2 } while ((Get-ScheduledTask -TaskPath '\HyprWin\' -TaskName 'Apply').State -eq 'Running')
Unregister-ScheduledTask -TaskPath '\HyprWin\' -TaskName 'Apply' -Confirm:$false
Get-Process komorebi, komorebi-bar, masir, AutoHotkey64 -ErrorAction SilentlyContinue |
    Select-Object Name, Id, SessionId | Format-Table -AutoSize
