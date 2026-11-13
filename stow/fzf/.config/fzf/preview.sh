#!/usr/bin/env bash
# fzf preview: colored tree for directories, bat for text, notice for binaries.
# Standalone on purpose: fzf runs previews in a plain sh, where shell aliases
# (e.g. bat -> batcat, fd -> fdfind) do not exist.

f=$1
[ -n "$f" ] || exit 0

bat_bin=$(command -v bat || command -v batcat)

if [ -d "$f" ]; then
  if command -v eza >/dev/null 2>&1; then
    eza --tree --level=2 -a --ignore-glob='.git|node_modules' --color=always --icons=never "$f" | head -200
  else
    tree -aC -L 2 -I '.git|node_modules' "$f" | head -200
  fi
elif file --mime "$f" | grep -q 'charset=binary'; then
  echo "$f is a binary file"
elif [ -n "$bat_bin" ]; then
  "$bat_bin" --style=numbers --color=always --line-range :500 "$f"
else
  head -500 "$f"
fi
