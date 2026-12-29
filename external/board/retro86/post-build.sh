#!/bin/sh
# Runs over target/ just before the squashfs is created.
set -eu
TARGET_DIR=$1
BOARD_DIR=$(cd "$(dirname "$0")" && pwd)
OVERLAY=$BOARD_DIR/rootfs-overlay

# Permissions for the overlay files: a Windows bind mount does not keep them
(cd "$OVERLAY" && find . -type f) | while read -r f; do
    case "$f" in
        ./usr/bin/*|./etc/init.d/*) chmod 0755 "$TARGET_DIR/$f" ;;
        *)                          chmod 0644 "$TARGET_DIR/$f" ;;
    esac
done
(cd "$OVERLAY" && find . -type d) | while read -r d; do
    chmod 0755 "$TARGET_DIR/$d"
done

# Mount points (the root is read-only, so they must exist in the squashfs)
mkdir -p "$TARGET_DIR/boot" "$TARGET_DIR/data" \
         "$TARGET_DIR/overlay/lower" "$TARGET_DIR/overlay/rw"

# GRUB drops its grub.cfg here; the real one lives on RETRO_BOOT
rm -rf "$TARGET_DIR/boot/grub"

# Fewer things in the image
rm -rf "$TARGET_DIR/usr/share/doc" "$TARGET_DIR/usr/share/man" \
       "$TARGET_DIR/usr/share/info" "$TARGET_DIR/usr/include"

# QEMU for SPARC: of all the firmware it needs only these
if [ -x "$TARGET_DIR/usr/bin/qemu-system-sparc" ]; then
    find "$TARGET_DIR/usr/share/qemu" -mindepth 1 -maxdepth 1 \
        ! -name 'openbios-sparc32' ! -name 'QEMU,*' ! -name keymaps -exec rm -rf {} +
fi

# Network is started by our own S40net (DHCP in the background)
rm -f "$TARGET_DIR/etc/init.d/S40network"
# ksmbd is started by our own S50smb
find "$TARGET_DIR/etc/init.d" -name 'S*ksmbd*' -delete
# Dropbear is started by our own S52ssh (host key on /data)
rm -f "$TARGET_DIR/etc/init.d/S50dropbear"

# User "retro" = alias of root (uid 0), for the console and FTP login. Its
# password (and root's) is set at boot from retro.conf by S41retro-auth.
grep -q '^retro:' "$TARGET_DIR/etc/passwd" || \
    echo 'retro:x:0:0:Retro86:/data:/bin/sh' >> "$TARGET_DIR/etc/passwd"
grep -q '^retro:' "$TARGET_DIR/etc/shadow" || \
    echo 'retro:*:10933:0:99999:7:::' >> "$TARGET_DIR/etc/shadow"
mkdir -p "$TARGET_DIR/etc/ksmbd"
