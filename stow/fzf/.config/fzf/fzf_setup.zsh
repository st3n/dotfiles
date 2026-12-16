#!/usr/bin/env zsh

# Debian/Ubuntu ship these as batcat/fdfind. Resolve the real binary once, so
# nothing depends on shell aliases (fzf previews and widgets run outside the
# interactive shell and never see aliases).
export FZF_FD="${commands[fd]:-${commands[fdfind]:-fd}}"
export FZF_BAT="${commands[bat]:-${commands[batcat]:-bat}}"

# Shared preview: colored tree for dirs, bat for files (see preview.sh)
export FZF_PREVIEW_CMD="${XDG_CONFIG_HOME:-$HOME/.config}/fzf/preview.sh {}"

export FD_OPTIONS="--strip-cwd-prefix --follow --exclude .git --exclude node_modules"
export FZF_DEFAULT_COMMAND="$FZF_FD --type f --type l --hidden -I $FD_OPTIONS"

# FZF options
export FZF_DEFAULT_OPTS='
--height 80% --border --multi --inline-info --ansi
--preview-window="right:hidden:wrap"
--bind "ctrl-o:execute(${XDG_CONFIG_HOME:-$HOME/.config}/fzf/open.sh {}),ctrl-p:toggle-preview,ctrl-d:half-page-down,ctrl-u:half-page-up,ctrl-a:select-all+accept,ctrl-y:execute-silent(echo {+} | pbcopy)"
'" --preview '$FZF_PREVIEW_CMD'"

# CTRL-T (preview comes from FZF_DEFAULT_OPTS; ? or ctrl-p toggles it)
export FZF_CTRL_T_COMMAND="rg --files --no-ignore --hidden --follow --glob '!.git/*'"
export FZF_CTRL_T_OPTS="--bind '?:toggle-preview'"

# CTRL-R: history lines are not files, so preview the command text itself
export FZF_CTRL_R_OPTS="--preview 'echo {}' --preview-window up:3:hidden:wrap"

# ALT-C
export FZF_ALT_C_COMMAND="$FZF_FD --type d --hidden --strip-cwd-prefix --exclude .git --exclude node_modules"

# Custom functions and commands for history, file navigation, etc.
fman() {
    man -k . | fzf -q "$1" --prompt='man> ' \
        --preview 'echo {} | tr -d "()" | awk "{print \$1}" | xargs -r man' \
        | tr -d '()' | awk '{print $1}' | xargs -r man
}

fpop() {
    d | fzf --height="20%" | cut -f 1 | source /dev/stdin
}

fcd() {
    local selection=$($FZF_FD --type d | fzf --multi --height=80% --border=rounded \
        --preview='tree -C {}' --preview-window='60%,border-sharp' \
        --prompt='Dirs > ' \
        --bind='del:execute(rm -ri {+})' \
        --bind='ctrl-p:toggle-preview' \
        --bind="ctrl-f:reload($FZF_FD --type f)" \
        --bind="ctrl-d:reload($FZF_FD --type d)" \
        --header '
            CTRL-D: show directories | CTRL-F: show files
            CTRL-P: toggle preview | DEL: delete selected files
            ENTER: open in editor' )

    [[ -d "$selection" ]] && cd "$selection" || eval "$EDITOR $selection"
}

rfv() {
    rg --color=always --line-number --no-heading --smart-case "${*:-}" |
    fzf --ansi --delimiter : \
        --preview '$FZF_BAT --color=always {1} --highlight-line {2}' \
        --preview-window 'up,60%,border-bottom' \
        --bind 'enter:become(nvim {1} +{2})'
}

fh() {
    (fc -l 1 || history) | fzf +s --tac | sed -re 's/^\s*[0-9]+\s*//' | runcmd
}

cx() { cd "$@" && l; }
f() { echo "$($FZF_FD --type f | fzf)" | pbcopy }
fv() { nvim "$($FZF_FD --type f | fzf)" }

