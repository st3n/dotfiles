#!/bin/bash

# Dynamically set the DISPLAY variable
export DISPLAY=$(who | awk '/\(:[0-9]+\)/ {print $2}' | head -n 1)

# Open Terminal and move it to workspace 3
systemd-run --user --scope ptyxis &
sleep 1
wmctrl -r :ACTIVE: -t 2 # Gnome workspaces are zero-indexed

# Open Firefox and move it to workspace 2
systemd-run --user --scope firefox &
sleep 1
wmctrl -r :ACTIVE: -t 1
