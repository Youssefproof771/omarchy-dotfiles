#!/bin/bash
# denon.image-picker: the mean colour and spread of each thumbnail given, so a
# flat background can show its hex (Paper P6). One line per file:
#   <path>\t<#hex>\t<stddev 0..1>
# Results are cached by path (the stock thumbnails are named by content), so
# each picture is measured once. Runs only when the picker opens.
cache_dir=${XDG_CACHE_HOME:-$HOME/.cache}/denon-image-picker
cache="$cache_dir/colors.tsv"
mkdir -p "$cache_dir"
touch "$cache"
for f in "$@"; do
  [[ -f $f ]] || continue
  line=$(awk -F '\t' -v p="$f" '$1 == p { print; exit }' "$cache")
  if [[ -z $line ]]; then
    read -r hex sd < <(nice -n 10 magick "$f" -resize 48x48! \
      \( +clone -scale 1x1! -format '#%[hex:p{0,0}] ' -write info: +delete \) \
      -colorspace gray -format '%[fx:standard_deviation]\n' info: 2>/dev/null)
    [[ -n $hex && -n $sd ]] || continue
    line=$(printf '%s\t%s\t%s' "$f" "${hex,,}" "$sd")
    printf '%s\n' "$line" >>"$cache"
  fi
  printf '%s\n' "$line"
done
