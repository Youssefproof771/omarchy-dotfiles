#!/bin/bash
# One sample for the System card (Paper T8): run only while the card is open.
# Prints key<TAB>value lines: cpu (0-100), cores (8 comma-separated 0-100
# buckets), memUsed/memTotal (GB), temp (°C), down/up (bytes per second).
iface=$(ip route show default 2>/dev/null | awk '{print $5; exit}')
net() { awk -v i="$iface:" '$1==i {print $2, $10}' /proc/net/dev; }
read -r rx1 tx1 < <(net)
mapfile -t s1 < <(grep '^cpu' /proc/stat)
sleep 0.5
read -r rx2 tx2 < <(net)
mapfile -t s2 < <(grep '^cpu' /proc/stat)
usage() { # $1 old line, $2 new line
  awk -v a="$1" -v b="$2" 'BEGIN { n=split(a,x," "); split(b,y," "); t=0; idle=0
    for (k=2; k<=n; k++) t += y[k]-x[k]; idle = (y[5]-x[5]) + (y[6]-x[6])
    printf "%d", (t > 0 ? 100*(t-idle)/t : 0) }'
}
echo -e "cpu\t$(usage "${s1[0]}" "${s2[0]}")"
n=$(( ${#s1[@]} - 1 )); vals=()
for ((c=1; c<=n; c++)); do vals+=("$(usage "${s1[c]}" "${s2[c]}")"); done
buckets=8; out=()
for ((b=0; b<buckets; b++)); do
  lo=$(( b * n / buckets )); hi=$(( (b+1) * n / buckets )); sum=0; cnt=0
  for ((c=lo; c<hi; c++)); do sum=$((sum + vals[c])); cnt=$((cnt+1)); done
  out+=("$(( cnt > 0 ? sum / cnt : 0 ))")
done
(IFS=,; echo -e "cores\t${out[*]}")
awk '/^MemTotal/ {t=$2} /^MemAvailable/ {a=$2} END { printf "memUsed\t%.1f\nmemTotal\t%.0f\n", (t-a)/1048576, t/1048576 }' /proc/meminfo
for h in /sys/class/hwmon/hwmon*; do
  case "$(cat "$h/name" 2>/dev/null)" in k10temp|coretemp|zenpower) echo -e "temp\t$(( $(cat "$h/temp1_input") / 1000 ))"; break;; esac
done
[ -n "$rx1" ] && [ -n "$rx2" ] && echo -e "down\t$(( (rx2 - rx1) * 2 ))\nup\t$(( (tx2 - tx1) * 2 ))"
