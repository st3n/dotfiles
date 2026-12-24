; Hyprland keybinds on Windows (komorebi tiling), ported from stow/hypr/.config/hypr/hyprland.conf.
; Same Super (Win) chords as on Linux; see the fzf cheat sheet on Win + /.
#Requires AutoHotkey v2.0
#SingleInstance Force
#UseHook true
InstallKeybdHook
InstallMouseHook
A_MenuMaskKey := "vkE8"   ; releasing Win after a chord must not open the Start menu
SetWinDelay -1
CoordMode "Mouse", "Screen"
TraySetIcon "shell32.dll", 16

BIN := EnvGet("ProgramFiles") "\komorebi\bin"
KOMOREBIC := BIN "\komorebic-no-console.exe"
if !EnvGet("KOMOREBI_CONFIG_HOME")
    EnvSet "KOMOREBI_CONFIG_HOME", EnvGet("USERPROFILE") "\.config\komorebi"
EnvSet "Path", EnvGet("Path") ";" BIN ";" EnvGet("ProgramFiles") "\masir\bin"

K(args) => Run('"' KOMOREBIC '" ' args, , "Hide")
KW(args) => RunWait('"' KOMOREBIC '" ' args, , "Hide")

KQuery(what) {
    tmp := A_Temp "\komorebi-query.txt"
    try FileDelete tmp
    RunWait(A_ComSpec ' /c ""' BIN '\komorebic.exe" query ' what ' > "' tmp '" 2>nul"', , "Hide")
    return FileExist(tmp) ? Trim(FileRead(tmp), " `t`r`n") : ""
}

; Bar watchdog: komorebi-bar can exit on its own (display/scale changes); bring it back like hypr-recover does waybar.
global reloading := false
BarWatchdog() {
    if !reloading && ProcessExist("komorebi.exe") && !ProcessExist("komorebi-bar.exe")
        Run('"' BIN '\komorebi-bar.exe" --config "' EnvGet("KOMOREBI_CONFIG_HOME") '\komorebi.bar.json"', , "Hide")
}
SetTimer BarWatchdog, 5000

; ---------- apps / launchers ----------
WEZ := EnvGet("ProgramFiles") "\WezTerm\wezterm-gui.exe"
PWSH := EnvGet("LOCALAPPDATA") "\Microsoft\WindowsApps\pwsh.exe"
YAZI := EnvGet("LOCALAPPDATA") "\Microsoft\WinGet\Links\yazi.exe"
POPUP_CFG := EnvGet("USERPROFILE") "\.config\wezterm\popup.lua"

#Enter::Run '"' WEZ '" start --always-new-process', EnvGet("USERPROFILE")   ; terminal (WSL Ubuntu when installed)
#+Enter::Run '"' WEZ '" start --always-new-process --domain local -- "' YAZI '"', EnvGet("USERPROFILE")   ; files (yazi)
#d::
#Space::Popup("launcher")                          ; app launcher
#+d::Popup("files")                                ; file finder
#b::Run "chrome.exe"                               ; browser
; Win + V is already Windows clipboard history, left untouched
#m::Popup("windows")                               ; window switcher
#/::Popup("keys")                                  ; keybinding cheat sheet
#+Backspace::Popup("power")                        ; power menu
#+n::Send "#n"                                     ; notification center
#+Space::NextLayout()                              ; English / Ukrainian

; fzf in a floating WezTerm (class fzf-popup), like fzf-popup on Linux; pressing the key again closes it.
Popup(tool) {
    if hwnd := WinExist("ahk_class fzf-popup") {
        WinClose hwnd
        return
    }
    Run '"' WEZ '" --config-file "' POPUP_CFG '" start --always-new-process --class fzf-popup -- "'
        . PWSH '" -NoLogo -NoProfile -ExecutionPolicy Bypass -File "' A_ScriptDir '\fzf\fzf-' tool '.ps1"', EnvGet("USERPROFILE")
    if hwnd := WinWait("ahk_class fzf-popup", , 5)
        WinActivate hwnd                           ; Windows may refuse the new window focus
}

NextLayout() {
    try PostMessage 0x50, 2, 0, , "A"              ; WM_INPUTLANGCHANGEREQUEST, INPUTLANGCHANGE_FORWARD
}

; ---------- window management ----------
#x::K("close")                                     ; close window
#+x::ForceKill()                                   ; force-kill a frozen window
#f::K("toggle-maximize")                           ; fullscreen
#+f::K("toggle-monocle")                           ; maximize, keep bar
#g::K("toggle-float")                              ; float
#c::CenterActive()                                 ; center floating window
#y::K("flip-layout horizontal")                    ; togglesplit
#p::K("promote")                                   ; pseudo -> promote to main area
#n::K("cycle-focus next")                          ; next window
#Backspace::
#^Backspace::Lock()                                ; lock
#^+x::QuitWM()                                     ; quit komorebi (deliberately awkward)
#z::ReloadAll()                                    ; full in-place recovery

ForceKill() {
    try ProcessClose WinGetPID("A")
}

Lock() => Run('schtasks.exe /run /tn "\HyprWin\Lock"', , "Hide")

CenterActive() {
    hwnd := WinExist("A")
    if !hwnd
        return
    WinGetPos &x, &y, &w, &h, hwnd
    MonitorGetWorkArea MonitorOf(x + w // 2, y + h // 2), &l, &t, &r, &b
    WinMove l + (r - l - w) // 2, t + (b - t - h) // 2, , , hwnd
}

MonitorOf(x, y) {
    loop MonitorGetCount() {
        MonitorGet A_Index, &l, &t, &r, &b
        if x >= l && x < r && y >= t && y < b
            return A_Index
    }
    return MonitorGetPrimary()
}

QuitWM() {
    KW("stop --bar --masir")
    ExitApp
}

ReloadAll() {
    global reloading := true
    ToolTip "Reloading komorebi..."
    KW("stop --bar --masir")
    KW("start --bar --masir")
    ToolTip
    Reload
}

; Focus / move / swap: vim keys (Win + L needs DisableLockWorkstation, set by install.ps1)
for key, dir in Map("h", "left", "j", "down", "k", "up", "l", "right") {
    Hotkey "#" key, Fn("focus " dir)
    Hotkey "#+" key, Fn("move " dir)
    Hotkey "#^" key, SwapFn(dir)
}
Fn(args) => (*) => K(args)
SwapFn(dir) => (*) => (KW("move " dir), KW("focus " Opposite(dir)))   ; swap, keep focus on the same slot
Opposite(dir) => Map("left", "right", "right", "left", "up", "down", "down", "up")[dir]

; Resize submap: Win + ; then h/j/k/l, leave with Enter / Space / ; / Esc
global resizeMode := false
#`;::SetResize(true)
SetResize(on) {
    global resizeMode := on
    ToolTip on ? "RESIZE  h/j/k/l   (Enter / Space / `; / Esc to leave)" : ""
}
#HotIf resizeMode
h::K("resize-axis horizontal decrease")
l::K("resize-axis horizontal increase")
j::K("resize-axis vertical increase")
k::K("resize-axis vertical decrease")
Enter::
Space::
`;::
Esc::SetResize(false)
#HotIf

; ---------- workspaces ----------
for i, key in ["q", "w", "e", "r", "t"] {
    Hotkey "#" key, Fn("focus-workspace " (i - 1))
    Hotkey "#+" key, Fn("move-to-workspace " (i - 1))
}
loop 9 {
    Hotkey "#" A_Index, Fn("focus-workspace " (A_Index - 1))
    Hotkey "#+" A_Index, Fn("move-to-workspace " (A_Index - 1))
}
#u::K("cycle-workspace previous")
#i::K("cycle-workspace next")
#+u::K("cycle-move-to-workspace previous")
#+i::K("cycle-move-to-workspace next")
#,::K("cycle-monitor previous")
#.::K("cycle-monitor next")
#+,::K("cycle-move-to-monitor previous")
#+.::K("cycle-move-to-monitor next")
#s::ToggleScratch()                                ; scratchpad
#+s::K("move-to-named-workspace scratch")
#o::K("focus-last-workspace")                      ; last workspace

ToggleScratch() {
    if KQuery("focused-workspace-name") = "scratch"
        K("focus-last-workspace")
    else
        K("focus-named-workspace scratch")
}

; ---------- screenshots ----------
; PrtSc is native (Snipping Tool region; Win11 also saves to Pictures\Screenshots).
#a::
#+a::Send "#+s"                                    ; region -> clipboard (+ file)

; ---------- mouse ----------
#LButton::DragMove()
#RButton::DragResize()
#WheelDown::K("cycle-workspace next")
#WheelUp::K("cycle-workspace previous")

WindowUnderMouse(&mx, &my) {
    MouseGetPos &mx, &my, &hwnd
    if !hwnd || WinGetClass(hwnd) ~= "^(Progman|WorkerW|Shell_TrayWnd|Shell_SecondaryTrayWnd)$"
        return 0
    WinActivate hwnd
    return hwnd
}

; Floating windows follow the pointer; tiled windows snap back into the layout on release
; (rearrange tiled windows with Win + Shift/Ctrl + h/j/k/l, or by dragging the title bar).
DragMove() {
    if !(hwnd := WindowUnderMouse(&mx, &my))
        return
    if WinGetMinMax(hwnd) = 1
        WinRestore hwnd
    WinGetPos &wx, &wy, , , hwnd
    while GetKeyState("LButton", "P") {
        MouseGetPos &nx, &ny
        WinMove wx + nx - mx, wy + ny - my, , , hwnd
        Sleep 10
    }
    K("retile")
}

; Floating windows resize from the nearest corner; tiled ones translate the drag into
; komorebi resize steps (40 px each) when the button is released.
DragResize() {
    if !(hwnd := WindowUnderMouse(&mx, &my))
        return
    WinGetPos &wx, &wy, &ww, &wh, hwnd
    left := mx < wx + ww // 2, top := my < wy + wh // 2
    floating := KQuery("focused-container-kind") = ""
    while GetKeyState("RButton", "P") {
        MouseGetPos &nx, &ny
        if floating {
            dx := nx - mx, dy := ny - my
            WinMove left ? wx + dx : wx, top ? wy + dy : wy
                , left ? ww - dx : ww + dx, top ? wh - dy : wh + dy, hwnd
        }
        Sleep 10
    }
    if floating
        return
    MouseGetPos &nx, &ny
    loop Abs((nx - mx) // 40)
        KW("resize-edge " (left ? "left " : "right ") (((nx > mx) != left) ? "increase" : "decrease"))
    loop Abs((ny - my) // 40)
        KW("resize-edge " (top ? "up " : "down ") (((ny > my) != top) ? "increase" : "decrease"))
}
