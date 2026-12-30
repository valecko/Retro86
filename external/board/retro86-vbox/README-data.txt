Retro86 VirtualBox - oddíl RETRO_DATA
=====================================

virtualbox/vms/<název>/  jeden adresář na stroj: <název>.vbox + image disků.
                    Stroj sem nakopírovaný (z VirtualBoxu 5.2 nebo staršího)
                    se zaregistruje při dalším spuštění VirtualBoxu z menu.
virtualbox/iso/     instalační CD a diskety
virtualbox/config/  nastavení VirtualBoxu
log/                virtualbox.log, Xorg.0.log, graphics.log z posledního běhu
ssh/                klíč SSH serveru; veřejné klíče patří do authorized_keys

Procesor nemá VT-x, takže VirtualBox spouští stroje v režimu raw mode: jen
32bitové systémy s jedním virtuálním procesorem. Uvolnění myši a klávesnice:
pravý Ctrl. Opuštění celé obrazovky: pravý Ctrl + F.
