#!/bin/bash
# Assembles the initramfs, the RETRO_BOOT and RETRO_DATA contents and the
# final retro86.img.
set -euo pipefail

BOARD_DIR=$(cd "$(dirname "$0")" && pwd)
B=$BINARIES_DIR
# Another profile can bring its own retro.conf, grub.cfg and README-data.txt
CONF_DIR=${RETRO_CONF_DIR:-$BOARD_DIR}

# --- 1) initramfs: busybox + its libraries + init -----------------------------
IR=$B/initramfs-root
rm -rf "$IR"
mkdir -p "$IR"/{bin,sbin,dev,proc,sys,lib,mnt/boot,mnt/lower,mnt/rw,newroot}
ln -s lib "$IR/lib64"

cp -L "$TARGET_DIR/bin/busybox" "$IR/bin/busybox"

# Copy an ELF file's NEEDED libraries (recursively) from target/
copy_libs() {
    local elf=$1 lib src
    local interp
    interp=$(readelf -l "$elf" 2>/dev/null | sed -n 's/.*interpreter: \(.*\)]/\1/p')
    if [ -n "$interp" ] && [ ! -e "$IR/lib/$(basename "$interp")" ]; then
        cp -L "$TARGET_DIR$interp" "$IR/lib/"
    fi
    for lib in $(readelf -d "$elf" | sed -n 's/.*Shared library: \[\(.*\)\]/\1/p'); do
        [ -e "$IR/lib/$lib" ] && continue
        src=""
        for d in lib lib64 usr/lib usr/lib64; do
            [ -e "$TARGET_DIR/$d/$lib" ] && { src=$TARGET_DIR/$d/$lib; break; }
        done
        [ -n "$src" ] || { echo "initramfs: $lib not found" >&2; exit 1; }
        cp -L "$src" "$IR/lib/$lib"
        copy_libs "$IR/lib/$lib"
    done
}
copy_libs "$IR/bin/busybox"

for a in sh ash cat cp echo grep head mkdir mount umount sed sleep usleep \
         touch blkid ls switch_root dmesg; do
    ln -s busybox "$IR/bin/$a"
done
install -m 0755 "$BOARD_DIR/initramfs/init" "$IR/init"
mknod -m 0600 "$IR/dev/console" c 5 1
mknod -m 0666 "$IR/dev/null" c 1 3

(cd "$IR" && find . | LC_ALL=C sort | cpio -o -H newc --owner 0:0 --quiet) \
    | gzip -9 > "$B/initrd.gz"

# --- 2) GRUB stage 1 for BIOS (genimage writes it to the MBR) -------------------
BOOTIMG=$(ls -1 "$BUILD_DIR"/grub2-*/build-i386-pc/grub-core/boot.img | head -n 1)
cp -f "$BOOTIMG" "$B/boot.img"

# --- 3) RETRO_BOOT contents ----------------------------------------------------
BF=$B/bootfs
rm -rf "$BF"
mkdir -p "$BF/EFI/BOOT" "$BF/boot/grub"
cp "$B/efi-part/EFI/BOOT/bootx64.efi" "$BF/EFI/BOOT/BOOTX64.EFI"
cp "$B/bzImage"          "$BF/boot/bzImage"
cp "$B/initrd.gz"        "$BF/boot/initrd.gz"
cp "$B/rootfs.squashfs"  "$BF/boot/rootfs.squashfs"
cp "$CONF_DIR/grub.cfg"  "$BF/boot/grub/grub.cfg"
# Files for Windows editing: CRLF line endings
sed 's/$/\r/' "$CONF_DIR/retro.conf"       > "$BF/retro.conf"
cat "$BOARD_DIR/README-boot.txt" "$CONF_DIR/README-data.txt" | sed 's/$/\r/' > "$BF/README.txt"

# --- 4) RETRO_DATA ------------------------------------------------------------
# media/<profile>/ (ROMs, system disks; never in git) becomes the contents of
# /data: an ext4 labelled RETRO_SEED that S20data grows on first boot. Without
# it, an empty placeholder that is formatted on first boot.
MEDIA=$BOARD_DIR/../../../media/${RETRO_PROFILE:-full}
rm -f "$B/data.raw"
if [ -d "$MEDIA" ] && [ -n "$(ls -A "$MEDIA")" ]; then
    [ -x "$TARGET_DIR/usr/sbin/resize2fs" ] || [ -x "$TARGET_DIR/sbin/resize2fs" ] || {
        echo "media/: this profile needs BR2_PACKAGE_E2FSPROGS_RESIZE2FS" >&2; exit 1; }
    mb=$(du -sm --apparent-size "$MEDIA" | cut -f1)
    "$HOST_DIR/sbin/mkfs.ext4" -q -F -L RETRO_SEED -b 4096 -J size=64 \
        -O ^metadata_csum_seed -E root_owner=0:0 -d "$MEDIA" \
        "$B/data.raw" "$((mb + mb / 20 + 160))M"
    echo ">>> RETRO_DATA contains media/${RETRO_PROFILE:-full} ($mb MB)"
else
    truncate -s 16M "$B/data.raw"
fi

# --- 5) Disk image ------------------------------------------------------------------
GENIMAGE_TMP=$BUILD_DIR/genimage.tmp
GENIMAGE_ROOT=$BUILD_DIR/genimage.root
rm -rf "$GENIMAGE_TMP" "$GENIMAGE_ROOT"
mkdir -p "$GENIMAGE_ROOT"
genimage \
    --rootpath   "$GENIMAGE_ROOT" \
    --tmppath    "$GENIMAGE_TMP" \
    --inputpath  "$B" \
    --outputpath "$B" \
    --config     "$BOARD_DIR/genimage.cfg"

echo
echo ">>> Done: $B/retro86.img"
ls -lh "$B/retro86.img" "$B/rootfs.squashfs" "$B/bzImage" "$B/initrd.gz"
