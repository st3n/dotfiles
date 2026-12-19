#!/usr/bin/env zsh

export PATH="$PATH:$HOME/bin:$HOME/.local/bin:/usr/local/bin:/opt/nvim-linux-x86_64/bin:$HOME/balena/bin:/usr/local/go/bin"
export PATH=$HOME/.cargo/bin:$HOME/scripts/:$PATH
export PATH="/opt/Qt/6.9.3/gcc_64/bin:$PATH"
export PATH="$PATH:$HOME/.arduino15/packages/arduino/tools/avr-gcc/7.3.0-atmel3.6.1-arduino7/bin"
export Qt6_ROOT="/opt/Qt/6.9.3/gcc_64"
export ARCHFLAGS="-arch $(uname -m)"
export AWS_PROFILE=admin
export AWS_REGION=eu-central-1
export PAGER=

# Machine-local secrets (API keys, tokens) — never tracked in git.
[ -f "$HOME/.config/zsh/secrets.zsh" ] && source "$HOME/.config/zsh/secrets.zsh"

setopt GLOB_DOTS
# alow more sophisticated glob patterns
setopt EXTENDEDGLOB
# alow ?, ~ and = to be used even if unmatched -
# http://zsh.sourceforge.net/Doc/Reease/Options.html#index-NOMATCH

# +------------+
# | NAVIGATION |
# +------------+

setopt AUTO_CD              # Go to foder path without using cd.

setopt AUTO_PUSHD           # Push the od directory onto the stack on cd.
setopt PUSHD_IGNORE_DUPS    # Do not store dupicates in the stack.
setopt PUSHD_SILENT         # Do not print the directory stack after pushd or popd.

setopt CORRECT              # Speling correction
setopt EXTENDED_GLOB        # Use extended globbing syntax.

# +---------+
# | HISTORY |
# +---------+

setopt EXTENDED_HISTORY          # Write the history fie in the ':start:elapsed;command' format.
#setopt # Share history between al sessions.
unsetopt SHARE_HISTORY
setopt HIST_EXPIRE_DUPS_FIRST    # Expire a dupicate event first when trimming history.
setopt HIST_IGNORE_DUPS          # Do not record an event that was just recorded again.
setopt HIST_IGNORE_ALL_DUPS      # Delete an old recorded event if a new event is a duplicate.
setopt HIST_FIND_NO_DUPS         # Do not dispay a previously found event.
setopt HIST_IGNORE_SPACE         # Do not record an event starting with a space.
setopt HIST_SAVE_NO_DUPS         # Do not write a dupicate event to the history file.
setopt HIST_VERIFY               # Do not execute immediatey upon history expansion.
setopt HIST_REDUCE_BLANKS
# Keep history within the shell
export HISTSIZE=10000
export SAVEHIST=10000
export HISTFILE="$HOME/.local/share/zsh/history"

# Don't save (or offer in autosuggestions) commands longer than 50 chars —
# keeps copy-pasted blobs out of history/completion noise.
zshaddhistory() {
  emulate -L zsh
  local line=${1%%$'\n'}
  (( ${#line} <= 50 ))
}

# +--------+

# Load and initialize the completion system, caching the dump once a day
# instead of rebuilding it on every shell start (startup latency).
autoload -Uz compinit
if [[ -n ${ZDOTDIR:-$HOME}/.zcompdump(#qN.mh+24) ]]; then
  compinit
else
  compinit -C
fi

if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

export LANG=en_US.UTF-8

if [[ -n $SSH_CONNECTION ]]; then
   export EDITOR='vim'
else
   export EDITOR='nvim'
fi
export PS_FORMAT='pid,ppid,user,pri,ni,vsz,rss,pcpu,pmem,tty,stat,args'

zstyle ':omz:update' mode auto      # auto reminder
zstyle ':omz:update' frequency 14 # in days

HYPHEN_INSENSITIVE="true"
DISABLE_AUTO_TITLE="true"
ENABLE_CORRECTION="true"
DISABLE_UNTRACKED_FILES_DIRTY="true"

plugins=(
  sudo
  rsync
	colorize
	zsh-autosuggestions
  aliases
  alias-finder
	fzf
	fzf-tab
	forgit
	fast-syntax-highlighting
	extract
	cp
	repo
	herdr
)

# fzf setup
# (the oh-my-zsh `fzf` plugin above already sources fzf's shell integration;
# don't also source ~/.fzf.zsh or completion/key-bindings get loaded twice)
export FZF_BASE=$HOME/.fzf
source $HOME/.config/fzf/fzf_setup.zsh
source $HOME/.config/fzf/find_files.zsh
source $HOME/.config/fzf/find_in_files.zsh
source $HOME/.config/fzf/fif.zsh
source $HOME/.config/fzf/fzf_kill.zsh

# zsh-autosuggestions
export ZSH_AUTOSUGGEST_STRATEGY=(history completion match_prev_cmd)
export ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=253"
export ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=20
# Mirrors the zshaddhistory length filter above, so suggestions never
# surface a long pasted command even from completion/match_prev_cmd strategies.
export ZSH_AUTOSUGGEST_HISTORY_IGNORE='?(#c51,)'
# export ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#ff00ff,bg=cyan,bold,underline"

# --------------------------------------------------------------------

# Path to your oh-my-zsh instalation.
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"
source $ZSH/oh-my-zsh.sh

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# shoud be after oh-my-zsh initialization
#source $FORGIT_INSTALL_DIR/completions/git-forgit.zsh
export PATH="$PATH:$FORGIT_INSTALL_DIR/bin"

if [ -f "$HOME/.bash_aliases" ] ; then
  source  "$HOME/.bash_aliases"
fi

#  Bindings
bindkey -v
# The time apse between <Esc> and changing to insert mode.
export KEYTIMEOUT=1
# Word movement just ike in my vim config.
bindkey -a e vi-forward-word-end
bindkey -a w vi-backward-word
bindkey -a E vi-forward-blank-word-end
bindkey -a W vi-backward-blank-word
#bindkey -a ge vi-forward-word
bindkey -a gw vi-backward-word-end
bindkey -a gE vi-forward-blank-word

bindkey '^k' up-line-or-search
bindkey '^j' down-line-or-search

bindkey '^y' autosuggest-execute
bindkey '^e' autosuggest-accept
bindkey '^q' autosuggest-toggle
bindkey '^n' forward-word

bindkey \^U backward-kill-line

# Ctrl-G: lazygit in the current directory. Runs outside the command line, so
# nothing lands in history, and the prompt is redrawn when lazygit exits.
lazygit-widget() {
  zle -I
  lazygit </dev/tty
  zle reset-prompt
}
zle -N lazygit-widget

# Ctrl-P: fzf file finder (find_files.zsh). Bound in both vi keymaps.
for _keymap in viins vicmd; do
  bindkey -M $_keymap '^P' fzf-find-files
  bindkey -M $_keymap '^G' lazygit-widget
done
unset _keymap

# ---------------- fzf-tab -----------------------------------------------------
# disabe sort when completing `git checkout`
zstyle ':completion:*:git-checkout:*' sort false
# set descriptions format to enabe group support
zstyle ':completion:*:descriptions' format '[%d]'
# set ist-colors to enable filename colorizing
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
# preview directory's content with exa when competing cd
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always $realpath'
# switch group using `,` and `.`
zstyle ':fzf-tab:*' switch-group ',' '.'
# NOTE: fzf-tab prefers GNU `gdd` over `dd`. Ubuntu's default `dd` is uutils, which blocks
# on `iflag=nonblock < /dev/tty` until Enter (empty popup after Tab). ~/.local/bin/gdd ->
# /usr/bin/gnudd fixes it. Recreate that symlink on a new machine.

#SCRIPTS_DIR="$HOME/scripts/init"
#for script in "$SCRIPTS_DIR"/*.sh ~/.config/fzf/*.bash; do
#  if [ -f "$script" ] && [ -r "$script" ]; then
#    emulate ksh -c ". $script"
#  fi
#done

function y() {
	local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
	command yazi "$@" --cwd-file="$tmp"
	IFS= read -r -d '' cwd < "$tmp"
	[ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd"
	rm -f -- "$tmp"
}

eval "$(zoxide init zsh)"

# Tab on a line that starts with `z` / `zi`: browse the whole zoxide database
# (best frecency first) in fzf, pre-filtered by whatever follows `z `, then cd.
# A dedicated widget, because bare `z<Tab>` is command-name completion and never
# reaches zoxide's argument completer. Any other line gets the normal Tab.
_zoxide_orig_tab=${${(z)"$(bindkey -M viins '^I')"}[2]}
_zoxide_tab() {
  if [[ $BUFFER == (z|zi)(|\ *) ]]; then
    local query="" sel
    [[ $BUFFER == *\ * ]] && query=${BUFFER#* }
    sel=$(zoxide query --list --exclude "$PWD" 2>/dev/null |
      fzf --no-multi --tiebreak=index --prompt='z> ' --query="$query" \
          --preview 'eza -1 -a --color=always --icons=never {}' \
          --preview-window='right:50%:wrap')
    if [[ -n $sel ]]; then
      BUFFER="z ${(q)sel}"
      CURSOR=$#BUFFER
      zle accept-line
    else
      zle reset-prompt
    fi
  else
    zle ${_zoxide_orig_tab:-expand-or-complete}
  fi
}
zle -N _zoxide_tab
bindkey -M viins '^I' _zoxide_tab

# >>> conda initialize >>>
# !! Contents within this block are managed by 'conda init' !!
__conda_setup="$("$HOME/miniforge3/bin/conda" 'shell.zsh' 'hook' 2> /dev/null)"
if [ $? -eq 0 ]; then
    eval "$__conda_setup"
else
    if [ -f "$HOME/miniforge3/etc/profile.d/conda.sh" ]; then
        . "$HOME/miniforge3/etc/profile.d/conda.sh"
    else
        export PATH="$HOME/miniforge3/bin:$PATH"
    fi
fi
unset __conda_setup
# <<< conda initialize <<<


# >>> mamba initialize >>>
# !! Contents within this block are managed by 'mamba shell init' !!
export MAMBA_EXE='/home/ihorhol/miniforge3/bin/mamba';
export MAMBA_ROOT_PREFIX='/home/ihorhol/miniforge3';
__mamba_setup="$("$MAMBA_EXE" shell hook --shell zsh --root-prefix "$MAMBA_ROOT_PREFIX" 2> /dev/null)"
if [ $? -eq 0 ]; then
    eval "$__mamba_setup"
else
    alias mamba="$MAMBA_EXE"  # Fallback on help from mamba activate
fi
unset __mamba_setup
# <<< mamba initialize <<<

# bun completions
[ -s "/home/igor/.bun/_bun" ] && source "/home/igor/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"
export PATH="$PATH:$(go env GOPATH)/bin"
