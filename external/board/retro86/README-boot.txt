Retro86 - oddíl RETRO_BOOT
==========================

retro.conf              nastavení (autostart, zvuk, datový oddíl)
boot/grub/grub.cfg      startovací menu (prodleva, parametry jádra)
boot/rootfs.squashfs    celý systém (jen pro čtení)
boot/rootfs.squashfs.old  předchozí verze (nepovinná, pro návrat zpět)

Aktualizace systému: rootfs.squashfs přejmenujte na rootfs.squashfs.old
a nakopírujte nový (i bzImage a initrd.gz, pokud se změnily).

Vaše data (virtuální stroje, ROM, hry) jsou na druhém oddílu RETRO_DATA (ext4).
