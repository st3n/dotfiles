#!/bin/bash
# Generates a Catppuccin Mocha gradient wallpaper (needs imagemagick). Usage: gen_wallpaper.sh out.png [WxH]
out="${1:?out.png}"; size="${2:-2560x1600}"; w=${size%x*}; h=${size#*x}
m=$(command -v magick || command -v convert)
"$m" -size "$size" radial-gradient:'#2a2b3d'-'#11111b' \
  \( -size "$size" xc:none -fill '#cba6f745' -draw "circle $((w/5)),$((h/4)) $((w/5)),$((h/4+h/3))" -blur 0x220 \) -composite \
  \( -size "$size" xc:none -fill '#89b4fa38' -draw "circle $((w*4/5)),$((h*3/4)) $((w*4/5)),$((h*3/4+h/3))" -blur 0x240 \) -composite \
  \( -size "$size" xc:none -fill '#f5c2e725' -draw "circle $((w*3/4)),$((h/5)) $((w*3/4)),$((h/5+h/5))" -blur 0x200 \) -composite \
  "$out"
