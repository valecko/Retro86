Retro86 - RETRO_BOOT partition
==============================

retro.conf              configuration (autostart, sound, data partition)
boot/grub/grub.cfg      boot menu (timeout, kernel parameters)
boot/rootfs.squashfs    the whole system (read-only)
boot/rootfs.squashfs.old  previous version (optional, for going back)

Updating the system: rename rootfs.squashfs to rootfs.squashfs.old
and copy the new one in (bzImage and initrd.gz too if they changed).

Your data (VMs, ROMs, games) is on the second partition, RETRO_DATA (ext4).
