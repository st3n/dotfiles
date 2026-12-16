#!/usr/bin/env bash
# Open files from inside fzf (ctrl-o). fzf's execute() runs the child in fzf's
# own process group, so Ctrl-Z in nvim would SIGTSTP fzf too and deadlock the
# shell waiting on it. Disable suspend in nvim here; fall back to less.
nvim --cmd 'nnoremap <C-z> <Nop>' --cmd 'tnoremap <C-z> <Nop>' "$@" || less -f "$@"
