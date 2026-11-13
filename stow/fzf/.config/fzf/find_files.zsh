#!/usr/bin/env zsh

# Ctrl-P: fuzzy-find files recursively under the current directory (fd feeds
# fzf) and insert the selection at the cursor, like Ctrl-F does for rg matches.
# Bound in .zshrc (after `bindkey -v`) so it lands in the vi keymaps.
fzf-find-files() {
  local -a sel
  sel=("${(@f)$(
    $FZF_FD --type f --type l --hidden --follow \
        --exclude .git --exclude node_modules --strip-cwd-prefix 2>/dev/null |
      fzf --multi --prompt='Files> ' --preview-window='right:60%:wrap'
  )}")
  [[ -n $sel ]] && LBUFFER+="${(j: :)${(@q)sel}} "
  zle reset-prompt
}
zle -N fzf-find-files
