#!/bin/bash
# Spustí počítače 86Boxu z media/ bez QEMU a bez obrazovky a zkontroluje, že DOS nastartuje
# z diskety, C: jde zapisovat a na D: jsou instalace Windows. Pracuje s kopiemi, zkušební
# disketa vznikne z DISK1.IMG. Vypíše, co DOS zapsal na disketu.
#   86box-disks.sh SEKUNDY POČÍTAČ...
# Spouští se v kontejneru:
#   docker run --rm --privileged --tmpfs /t:exec -v retro86-work:/work:ro \
#       -v <projekt>/media/core2:/m:ro -v <projekt>/tests/retro86:/s:ro \
#       retro86-net bash /s/86box-disks.sh 100 dos622 win95
# Sestavený systém je v $TARGET (výchozí /work/output/target).
secs=$1; shift
R=/t/r; B=$R/data/86box
mkdir -p $R /t/u /t/w
mount -t overlay o -o lowerdir="${TARGET:-/work/output/target}",upperdir=/t/u,workdir=/t/w $R || exit 1
mkdir -p $B/disks/win95sr2 $B/roms $B/vms $R/run/user $R/tmp
mount -t proc p $R/proc; mount --bind /dev $R/dev
touch $B/disks/win95sr2/win95sr2.iso
mount --bind /m/86box/disks/win95sr2/win95sr2.iso $B/disks/win95sr2/win95sr2.iso || exit 1

cp /m/86box/disks/dos622/DISK1.IMG /t/test.img; chmod u+w /t/test.img
printf 'country=001\r\n' | mcopy -o -i /t/test.img - ::/CONFIG.SYS
sed 's/$/\r/' <<'D' | mcopy -o -i /t/test.img - ::/AUTOEXEC.BAT
@echo off
ver > a:\out.txt
echo x > c:\x.txt
if exist c:\x.txt echo C WRITE OK >> a:\out.txt
del c:\x.txt
dir c: >> a:\out.txt
dir d: >> a:\out.txt
if exist d:\win95\setup.exe echo SETUP OK >> a:\out.txt
if exist d:\win311cz\setup.exe echo SETUP OK >> a:\out.txt
echo END >> a:\out.txt
D

for vm in "$@"; do
    cp -r "/m/86box/vms/$vm" $B/vms/ && cp /t/test.img "$B/vms/$vm/test.img" || exit 1
    sed -i "s#disks/dos622/DISK1.IMG#vms/$vm/test.img#" "$B/vms/$vm/86box.cfg"
    grep -q test.img "$B/vms/$vm/86box.cfg" || { echo "FAIL $vm: DISK1.IMG is not in 86box.cfg"; exit 1; }
    mkdir -p -m 700 "$R/run/user/$vm"
    chroot $R /usr/bin/env HOME=/tmp LC_ALL=en_US.UTF-8 XDG_RUNTIME_DIR="/run/user/$vm" \
        QT_QPA_PLATFORM=offscreen ALSOFT_DRIVERS=null \
        86Box -P "/data/86box/vms/$vm" -R /data/86box/roms >"/t/$vm.log" 2>&1 &
done
out() { mtype -i "$B/vms/$1/test.img" ::/out.txt 2>/dev/null | tr -d '\r'; }
end=$((SECONDS + secs))
while [ $SECONDS -lt $end ]; do
    left=0; for vm in "$@"; do out "$vm" | grep -q '^END' || left=1; done
    [ $left = 0 ] && break
    sleep 3
done
rc=0
for vm in "$@"; do
    echo "== $vm"; out "$vm"
    if out "$vm" | grep -q '^C WRITE OK' && out "$vm" | grep -q '^SETUP OK' && out "$vm" | grep -q '^END'; then
        echo "OK $vm"
    else
        echo "FAIL $vm"; tail -5 "/t/$vm.log"; rc=1
    fi
done
exit $rc
