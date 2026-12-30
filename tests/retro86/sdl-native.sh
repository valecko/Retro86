#!/bin/bash
# Pustí SDL emulátor ze sestaveného systému bez QEMU (chroot v kontejneru) a uloží
# poslední snímek jeho okna. Neověří framebuffer, klávesy, zvuk ani menu.
#   sdl-native.sh NÁZEV SEKUNDY "složky z media" PŘÍKAZ...   -> /o/NÁZEV.png, /o/NÁZEV.log
# Spouští se v kontejneru (složky z media se kopírují do paměti):
#   docker run --rm --privileged --tmpfs /t:exec -v retro86-work:/work:ro \
#       -v <projekt>/media/core2:/m:ro -v <projekt>/tests/retro86:/s:ro -v <výstup>:/o \
#       retro86-net bash /s/sdl-native.sh ...
# Sestavený systém je v $TARGET (výchozí /work/output/target).
name=$1 secs=$2 dirs=$3; shift 3
R=/t/r; F=$R/tmp/frames
mkdir -p $R /t/u /t/w
mount -t overlay o -o lowerdir="${TARGET:-/work/output/target}",upperdir=/t/u,workdir=/t/w $R || exit 1
mkdir -p $R/data $F
for d in $dirs; do mkdir -p "$R/data/$(dirname "$d")"; cp -r "/m/$d" "$R/data/$d" || exit 1; done
mount -t proc p $R/proc; mount --bind /dev $R/dev
export HOME=/tmp SDL_AUDIODRIVER=dummy SDL_VIDEODRIVER=evdev SDL_RENDER_DRIVER=software \
    SDL_VIDEO_DUMMY_SAVE_FRAMES=1
chroot $R /bin/sh -c 'cd /tmp/frames; exec "$@"' sh "$@" </dev/null >"/o/$name.log" 2>&1 &
pid=$!
# SDL ukládá každý snímek do nového souboru: průběžně se mažou všechny kromě dvou posledních.
for i in $(seq $((secs * 2))); do
    ls -t $F | grep window1- | tail -n +3 | sed "s|^|$F/|" | xargs -r rm -f
    sleep .5
done
kill -0 $pid 2>/dev/null || echo "emulator has exited"
frame=$(ls -t $F | grep window1- | sed -n 2p)      # nejnovější může být rozepsaný
if [ -n "$frame" ] && bmptopnm "$F/$frame" 2>/dev/null | pnmtopng >"/o/$name.png" 2>/dev/null; then
    echo "OK $name: $frame"; rc=0
else
    echo "FAIL $name: no picture"; tail -5 "/o/$name.log"; rc=1
fi
kill -9 $pid 2>/dev/null
exit $rc
