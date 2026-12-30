#!/bin/bash
# Běží uvnitř sestavovacího kontejneru. Použití: br.sh [příkaz] [argumenty make...]
#   build (výchozí)  podle potřeby nastaví, sestaví a zkopíruje image do /out
#   defconfig        (znovu) použije defconfig profilu
#   menuconfig, linux-menuconfig, busybox-menuconfig, savedefconfig,
#   clean, <libovolný cíl make z Buildrootu>
#   shell            interaktivní shell v kontejneru
# RETRO_PROFILE vybírá image (každý má vlastní výstupní adresář):
#   full (výchozí)   86Box + DOSBox, Core 2 (OptiPlex)  -> retro86.img
#   dosbox-atom      jen DOSBox, Atom D525 / GMA 3150    -> retro86-dosbox-atom.img
#   dosbox-atom-fb   DOSBox 0.74-3 na framebufferu       -> retro86-dosbox-atom-fb.img
#   core2            86Box, DOSBox, Mac, Sun, Atari, SIMH, Hercules -> retro86-core2.img
#   mac-sun          emulátory Macintosh a Sun SPARC     -> retro86-mac-sun.img
#   virtualbox       VirtualBox 5.2 bez VT-x (OptiPlex 320/330) -> retro86-virtualbox.img
set -euo pipefail

SRC=/src
EXT=$SRC/external
PROFILE=${RETRO_PROFILE:-full}
case "$PROFILE" in
    full)        DEFCONFIG=retro86_x86_64_defconfig;     O=/work/output;             IMG=retro86.img ;;
    dosbox-atom) DEFCONFIG=retro86_dosbox_atom_defconfig; O=/work/output-dosbox-atom; IMG=retro86-dosbox-atom.img ;;
    dosbox-atom-fb) DEFCONFIG=retro86_dosbox_atom_fb_defconfig; O=/work/output-dosbox-atom-fb; IMG=retro86-dosbox-atom-fb.img ;;
    core2)       DEFCONFIG=retro86_core2_defconfig;      O=/work/output;             IMG=retro86-core2.img ;;
    mac-sun)     DEFCONFIG=retro86_mac_sun_defconfig;    O=/work/output-mac-sun;     IMG=retro86-mac-sun.img ;;
    virtualbox)  DEFCONFIG=retro86_virtualbox_defconfig; O=/work/output-virtualbox; IMG=retro86-virtualbox.img ;;
    *) echo "Unknown RETRO_PROFILE '$PROFILE' (full, dosbox-atom, dosbox-atom-fb, core2, mac-sun, virtualbox)" >&2; exit 1 ;;
esac
BR_VERSION=$(tr -d '[:space:]' < "$SRC/BUILDROOT_VERSION")
BR=/work/buildroot-$BR_VERSION

mkdir -p /work/dl /work/ccache

if [ ! -d "$BR" ]; then
    echo ">>> Downloading Buildroot $BR_VERSION"
    git clone --depth 1 -b "$BR_VERSION" https://gitlab.com/buildroot.org/buildroot.git "$BR"
fi

brmake() { make -C "$BR" O="$O" "$@"; }

do_defconfig() { brmake BR2_EXTERNAL="$EXT" "$DEFCONFIG"; }

cmd=${1:-build}
[ $# -gt 0 ] && shift

case "$cmd" in
    defconfig)
        do_defconfig
        ;;
    build)
        [ -f "$O/.config" ] || do_defconfig
        brmake "$@"
        mkdir -p /out
        cp -v "$O/images/retro86.img" "/out/$IMG"
        ;;
    shell)
        cd "$O" 2>/dev/null || cd /work
        exec bash
        ;;
    *)
        [ -f "$O/.config" ] || do_defconfig
        brmake "$cmd" "$@"
        ;;
esac
