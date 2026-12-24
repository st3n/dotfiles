# Shared by the fzf-*.ps1 popups: fresh PATH, UTF-8 and the Catppuccin Mocha fzf theme (same as stow/bin/.local/bin/fzf-common).
$env:Path = @(
    [Environment]::GetEnvironmentVariable('Path', 'Machine')
    [Environment]::GetEnvironmentVariable('Path', 'User')
    "$env:ProgramFiles\fzf\bin"
    "$env:ProgramFiles\komorebi\bin"
    "$env:ProgramFiles\WezTerm"
    "$env:LOCALAPPDATA\Microsoft\WinGet\Links"
) -join ';'
[Console]::InputEncoding = [Console]::OutputEncoding = $OutputEncoding = [Text.UTF8Encoding]::new($false)
$env:FZF_DEFAULT_OPTS = @(
    "--layout=reverse --border=rounded --padding=1 --info=inline-right"
    "--pointer=▶ --marker=✓ --prompt=`"❯ `" --cycle"
    "--color=bg+:#313244,bg:#1e1e2e,spinner:#f5e0dc,hl:#f38ba8"
    "--color=fg:#cdd6f4,header:#f38ba8,info:#cba6f7,pointer:#f5e0dc"
    "--color=marker:#b4befe,fg+:#cdd6f4,prompt:#cba6f7,hl+:#f38ba8"
    "--color=selected-bg:#45475a,border:#6c7086,label:#cdd6f4,preview-border:#45475a"
) -join ' '
$env:BAT_THEME = 'Catppuccin Mocha'
if (-not (bat --list-themes 2>$null | Select-String -SimpleMatch 'Catppuccin Mocha')) { $env:BAT_THEME = 'Monokai Extended' }

# Bring a window to the front even when Windows' foreground lock would refuse it.
function Set-Foreground([long]$hwnd) {
    if (-not ('HyprWin.User32' -as [type])) {
        Add-Type -Namespace HyprWin -Name User32 -MemberDefinition @'
[DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
[DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int cmd);
[DllImport("user32.dll")] public static extern bool IsIconic(IntPtr h);
[DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
'@
    }
    $h = [IntPtr]$hwnd
    if ([HyprWin.User32]::IsIconic($h)) { [void][HyprWin.User32]::ShowWindow($h, 9) }
    [HyprWin.User32]::keybd_event(0x12, 0, 0, [UIntPtr]::Zero)   # a synthetic Alt tap unlocks SetForegroundWindow
    [HyprWin.User32]::keybd_event(0x12, 0, 2, [UIntPtr]::Zero)
    [void][HyprWin.User32]::SetForegroundWindow($h)
}

# Start a detached program (outlives the popup).
function Start-Detached([string]$file, [string[]]$arguments) {
    if ($arguments) { Start-Process -FilePath $file -ArgumentList $arguments } else { Start-Process -FilePath $file }
}
