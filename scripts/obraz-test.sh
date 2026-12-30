#!/bin/sh
# Diagnostika obrazu na běžícím Retro86. Zkopírujte do \\<IP>\data\ a v menu
# "Command line" spusťte:   sh /data/obraz-test.sh
# Potom napište "exit" a spusťte 86Box. Výsledky jsou v \\<IP>\data\log\
FB=${FB:-/dev/fb0}
SYS=${SYS:-/sys/class/graphics/fb0}
OUT=${OUT:-/data/log}
WAIT=${WAIT:-20}
mkdir -p "$OUT"

W=$(cut -d, -f1 "$SYS/virtual_size")
H=$(cut -d, -f2 "$SYS/virtual_size")
STRIDE=$(cat "$SYS/stride")
{
    echo "fb: ${W}x$H stride $STRIDE bpp $(cat "$SYS/bits_per_pixel") name $(cat "$SYS/name")"
    cat /proc/cmdline
    grep -m1 'model name' /proc/cpuinfo
    grep -m1 flags /proc/cpuinfo
    dmesg
} >"$OUT/test-info.txt" 2>&1

BAND=$((H / 4 * STRIDE))
pattern() {
    # 1: černobílé sloupce široké 1 px   2: sloupce široké 2 px
    yes aaaabbb | tr 'ab\n' '\000\377\377' | head -c "$BAND"
    yes aaaaaaaabbbbbbb | tr 'ab\n' '\000\377\377' | head -c "$BAND"
    # 3: řádky vysoké 1 px
    i=0
    while [ $i -lt $((H / 8)) ]; do
        head -c "$STRIDE" /dev/zero
        tr '\000' '\377' </dev/zero | head -c "$STRIDE"
        i=$((i + 1))
    done
    # 4: červenočerné sloupce široké 1 px (bajty B G R X)
    yes aabaaaa | tr 'ab\n' '\000\377\000' | head -c "$BAND"
}
pattern >"$OUT/test-pattern.raw" 2>/dev/null
SIZE=$(wc -c <"$OUT/test-pattern.raw")

clear
cat "$OUT/test-pattern.raw" >"$FB"
sleep "$WAIT"
head -c "$SIZE" "$FB" >"$OUT/test-readback.raw"
clear

# Co je ve framebufferu, když běží 86Box
( for t in 1 2 3 4; do
      sleep 30
      head -c $((H * STRIDE)) "$FB" >"$OUT/fb-$t.raw"
  done; sync ) >/dev/null 2>&1 &

echo "Now type: exit"
echo "and start 86Box within 30 seconds. Leave it on screen for 2 minutes."
