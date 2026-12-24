# Run by the elevated "\HyprWin\Lock" task (Win + Backspace).
# DisableLockWorkstation=1 frees Win + L for "focus right", but it also blocks LockWorkStation,
# so locking briefly lifts it. The key is under HKCU\...\Policies, which needs elevation to write.
$key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\System'
Set-ItemProperty $key DisableLockWorkstation 0 -Type DWord
rundll32.exe user32.dll,LockWorkStation
Start-Sleep -Seconds 2
Set-ItemProperty $key DisableLockWorkstation 1 -Type DWord
