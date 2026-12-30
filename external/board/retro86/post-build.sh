#!/bin/sh
# Spouští se nad target/ těsně před vytvořením squashfs.
set -eu
TARGET_DIR=$1
BOARD_DIR=$(cd "$(dirname "$0")" && pwd)
OVERLAY=$BOARD_DIR/rootfs-overlay

# Práva souborů z overlay: bind mount z Windows je nezachová
(cd "$OVERLAY" && find . -type f) | while read -r f; do
    case "$f" in
        ./usr/bin/*|./etc/init.d/*) chmod 0755 "$TARGET_DIR/$f" ;;
        *)                          chmod 0644 "$TARGET_DIR/$f" ;;
    esac
done
(cd "$OVERLAY" && find . -type d) | while read -r d; do
    chmod 0755 "$TARGET_DIR/$d"
done

# Přípojné body (kořen je jen pro čtení, takže musí být ve squashfs)
mkdir -p "$TARGET_DIR/boot" "$TARGET_DIR/data" \
         "$TARGET_DIR/overlay/lower" "$TARGET_DIR/overlay/rw"

# GRUB sem uloží svůj grub.cfg; skutečný je na RETRO_BOOT
rm -rf "$TARGET_DIR/boot/grub"

# Méně věcí v image
rm -rf "$TARGET_DIR/usr/share/doc" "$TARGET_DIR/usr/share/man" \
       "$TARGET_DIR/usr/share/info" "$TARGET_DIR/usr/include"

# QEMU pro SPARC: z celého firmwaru potřebuje jen tyto soubory
if [ -x "$TARGET_DIR/usr/bin/qemu-system-sparc" ]; then
    find "$TARGET_DIR/usr/share/qemu" -mindepth 1 -maxdepth 1 \
        ! -name 'openbios-sparc32' ! -name 'QEMU,*' ! -name keymaps -exec rm -rf {} +
fi

# Síť spouští vlastní S40net (DHCP na pozadí)
rm -f "$TARGET_DIR/etc/init.d/S40network"
# ksmbd spouští vlastní S50smb
find "$TARGET_DIR/etc/init.d" -name 'S*ksmbd*' -delete
# Dropbear spouští vlastní S52ssh (klíč serveru na /data)
rm -f "$TARGET_DIR/etc/init.d/S50dropbear"

# Uživatel "retro" = alias roota (uid 0) pro přihlášení na konzoli a FTP. Jeho
# heslo (i heslo roota) nastavuje při startu S41retro-auth z retro.conf.
grep -q '^retro:' "$TARGET_DIR/etc/passwd" || \
    echo 'retro:x:0:0:Retro86:/data:/bin/sh' >> "$TARGET_DIR/etc/passwd"
grep -q '^retro:' "$TARGET_DIR/etc/shadow" || \
    echo 'retro:*:10933:0:99999:7:::' >> "$TARGET_DIR/etc/shadow"
mkdir -p "$TARGET_DIR/etc/ksmbd"
