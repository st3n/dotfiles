alias vim='nvim'
alias vi='nvim'

alias zshconfig="vim ~/.zshrc"
alias ohmyzsh="vim ~/.oh-my-zsh"

alias lazy_nvimconfig="vim $HOME/.local/share/nvim/lazy/LazyVim/"
alias nvimconfig="vim ~/.config/nvim"
alias tmuxconfig="vim ~/.config/tmux"

alias bathelp='bat --plain --language=help'
help() {
  "$@" --help | bathelp
}

#alias -g -- -h="-h | bat --language=Manpage --style=plain"
#alias -g -- --help="--help | bat --language=Manpage --style=plain"

alias ipp='curl https://ipecho.net/plain; echo'
alias pbcopy="xclip -sel clip"

alias mini_amba='minicom -D /dev/serial/by-id/usb-FTDI_FT230X_Basic_UART_DK0CYS10-if00-port0 -b 115200 -C $(date +'%Y-%m-%d-%T')-amba.txt'
alias mini_amba_2='minicom -D /dev/serial/by-id/usb-FTDI_FT230X_Basic_UART_DK0CZ2KQ-if00-port0 -b 115200 -C $(date +'%Y-%m-%d-%T')-amba2.txt'
alias mini_stm="minicom -D /dev/serial/by-id/usb-FTDI_FT230X_Basic_UART_DK0D14I9-if00-port0 -b 115200 -C $(date +"%Y-%m-%d-%T")-stm32.txt"
alias mini_stm_2="minicom -D /dev/serial/by-id/usb-FTDI_FT230X_Basic_UART_DK0CZ7CA-if00-port0 -b 115200 -C $(date +"%Y-%m-%d-%T")-stm32.txt"

alias mini_dialog="minicom -D /dev/serial/by-path/pci-0000:00:14.0-usb-0:2.2:1.0-port0 -b 115200 -C $(date +"%Y-%m-%d-%T")-dialog.txt"

alias mini_rasp5="sudo minicom -D /dev/serial/by-id/usb-Raspberry_Pi_Debug_Probe__CMSIS-DAP__E6633861A32D992C-if01 -b 115200 -C $(date +"%Y-%m-%d-%T")-raspberrypi.txt"
alias mini_rasp4="sudo minicom -D  /dev/serial/by-id/usb-FTDI_FT232R_USB_UART_A50285BI-if00-port0 -b 115200 -C $(date +"%Y-%m-%d-%T")-raspberrypi.txt"
alias mini_cm5="sudo minicom -D /dev/serial/by-id/usb-FTDI_FT232R_USB_UART_A50285BI-if00-port0  -b 115200 -C $(date +"%Y-%m-%d-%T")-raspberrypi.txt"

alias as-tree='tree --fromfile'

alias glinfo='glxinfo | grep -e OpenGL.vendor -e OpenGL.renderer'

# List only directories

alias makectags='ctags -R --c++-kinds=+p --fields=+iaS --extras=+q /usr/include'
alias bat='batcat' # if your system only has batcat

alias makectags='ctags -R --c++-kinds=+p --fields=+iaS --extra=+q /usr/include'
alias lsd='ls -l | grep "^d"'
# Eza
alias l="eza -l --icons --git -a"
alias lt="eza --tree --level=2 --long --icons --git"
alias ltree="eza --tree --level=2  --icons --git"
alias ll='eza -bghHlS'

alias dut="du -h --max-depth=3 . 2>/dev/null | sort -h | tail -n 5"
alias arduino-ide='~/bin/arduino-ide_2.3.7_Linux_64bit/arduino-ide'
alias stm32cubemx='/opt/st/STM32CubeMX/STM32CubeMX'
alias stm32cubeide='/opt/st/stm32cubeide_2.0.0/stm32cubeide_wayland'

# Folder size in human readable format
alias dus='du -sh'                                   # dus <folder>: total size of folder
alias dud='du -h --max-depth=1 2>/dev/null | sort -h' # dud [folder]: size of each subfolder, sorted
