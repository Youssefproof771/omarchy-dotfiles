#!/bin/bash
# denon.about: one reading of this machine, as key=value lines. Run once each
# time the About card or the Settings page opens; nothing here polls.
# Every probe is local (no network); a probe that fails leaves its key empty.

kv() { printf '%s=%s\n' "$1" "$(printf '%s' "$2" | tr '\n=' '  ')"; }

host=$(hostnamectl --pretty 2>/dev/null)
[[ -n $host ]] || host=$(cat /etc/hostname 2>/dev/null)
kv host "$host"

if command -v hostnamectl >/dev/null; then
  hj=$(hostnamectl --json=short 2>/dev/null)
  kv model "$(jq -r '.HardwareModel // ""' <<<"$hj" 2>/dev/null)"
  kv vendor "$(jq -r '.HardwareVendor // ""' <<<"$hj" 2>/dev/null)"
  kv chassis "$(jq -r '.Chassis // ""' <<<"$hj" 2>/dev/null)"
fi

cpu_model=$(LC_ALL=C lscpu 2>/dev/null | sed -n 's/^Model name:[[:space:]]*//p' | head -1)
kv cpu_model "$cpu_model"
kv threads "$(nproc --all 2>/dev/null)"
per=$(LC_ALL=C lscpu 2>/dev/null | sed -n 's/^Core(s) per socket:[[:space:]]*//p' | head -1)
sockets=$(LC_ALL=C lscpu 2>/dev/null | sed -n 's/^Socket(s):[[:space:]]*//p' | head -1)
[[ $per =~ ^[0-9]+$ && $sockets =~ ^[0-9]+$ ]] && kv cores "$((per * sockets))"
kv max_mhz "$(LC_ALL=C lscpu 2>/dev/null | sed -n 's/^CPU max MHz:[[:space:]]*//p' | head -1)"

kv mem_kb "$(awk '/^MemTotal:/ { print $2 }' /proc/meminfo)"

# Graphics: the name an APU carries in its model ("... w/ Radeon 880M"),
# otherwise the bracketed name lspci gives each display controller.
gpu=""
[[ $cpu_model == *" w/ "* ]] && gpu="${cpu_model##* w/ } (integrated)"
if [[ -z $gpu ]] && command -v lspci >/dev/null; then
  gpu=$(lspci -mm 2>/dev/null | awk -F'"' '$2 ~ /VGA|3D|Display/ { print $6 }' |
    sed -E 's/.*\[([^]]+)\].*/\1/' | paste -sd '+' | sed 's/+/ + /g')
fi
kv gpu "$gpu"

# Display: the built-in panel first, else the first screen.
if command -v hyprctl >/dev/null; then
  kv display "$(hyprctl monitors -j 2>/dev/null | jq -r '
    (map(select(.name | test("^eDP"))) + .)[0] // empty
    | "\(.width)x\(.height)@\(.refreshRate | round)@\(.scale)@\(if (.name | test("^eDP")) then "built-in" else "" end)"' 2>/dev/null)"
  kv screens "$(hyprctl monitors -j 2>/dev/null | jq 'length' 2>/dev/null)"
  kv hyprland "$(hyprctl version -j 2>/dev/null | jq -r '.tag // ""' 2>/dev/null)"
fi

kv kernel "$(uname -r)"
kv uptime "$(cut -d' ' -f1 /proc/uptime)"
kv omarchy "$(omarchy-version 2>/dev/null)"
kv channel "$(omarchy-version-channel 2>/dev/null)"
kv theme "$(omarchy-theme-current 2>/dev/null)"
