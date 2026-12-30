Retro86 - oddíl RETRO_DATA
==========================

86box/roms/         další ROM pro 86Box (standardní sada ROM v6.0 už je
                    součástí systému)
86box/vms/<název>/  jeden adresář na stroj: 86box.cfg + image disků.
                    Nejjednodušší: stroj vytvořit a vyladit v 86Boxu ve
                    Windows a potom sem zkopírovat celý adresář.
dosbox/<název>/     jeden adresář na hru. Je-li v něm dosbox.conf, použije se
                    (mount, autoexec); bez něj se adresář stane diskem C:.
                    Položka menu "DOSBox prompt" = celý adresář dosbox/
                    jako C:.
mac/basilisk2/      image Mac + Sun: soubor s ROM Macu (ROM) a image disků
mac/sheepshaver/    (*.dsk *.img *.hfv, CD *.iso *.toast) se najdou samy;
                    nastavení je v prefs.
mac/minivmac/       vMac.ROM (Macintosh Plus) a disk1.dsk, disk2.dsk ...
mac/share/          v Basilisku II a SheepShaveru se objeví jako disk "Unix"
sparc/<název>/      stroj Sun: disk.qcow2, CD *.iso, nastavení machine.conf
                    Ctrl+Alt+Backspace požádá emulátor Macu nebo Sunu
                    o ukončení; druhý stisk ho ukončí.
log/                86box.log + graphics.log z posledního běhu 86Boxu,
                    gamma.log = tabulka barev grafiky Intel
ssh/                klíč SSH serveru; veřejné klíče patří do authorized_keys
config/             nastavení emulátorů, hlasitost zvuku
home/               domovský adresář

Menu 86Boxu na obrazovce: pravý Ctrl + F11
