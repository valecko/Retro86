#!/bin/bash
# Runs inside the builder container. Usage: br.sh [command] [make args...]
#   build (default)  configure if needed, build, copy the image to /out
#   defconfig        (re)apply the profile's defconfig
#   menuconfig, linux-menuconfig, busybox-menuconfig, savedefconfig,
#   clean, <any Buildroot make target>
#   shell            interactive shell in the container
# RETRO_PROFILE selects the image (each has its own output directory):
#   full (default)   86Box + DOSBox, Core 2 (OptiPlex)  -> retro86.img
#   dosbox-atom      DOSBox only, Atom D525 / GMA 3150   -> retro86-dosbox-atom.img
#   dosbox-atom-fb   DOSBox 0.74-3 on the framebuffer    -> retro86-dosbox-atom-fb.img
#   core2            86Box, DOSBox, Mac, Sun, Atari, SIMH, Hercules -> retro86-core2.img
#   mac-sun          Macintosh and Sun SPARC emulators   -> retro86-mac-sun.img
#   virtualbox       VirtualBox 5.2 without VT-x (OptiPlex 320/330) -> retro86-virtualbox.img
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
