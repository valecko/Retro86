Retro86 - RETRO_DATA partition
==============================

86box/roms/         extra 86Box ROMs (the standard ROM set v6.0 is already
                    built into the system)
86box/vms/<name>/   one directory per machine: 86box.cfg + disk images.
                    Easiest: create and tune the VM in 86Box on Windows,
                    then copy the whole directory here.
dosbox/<name>/      one directory per game. With a dosbox.conf inside, that
                    file is used (mount, autoexec); without one, the directory
                    becomes drive C:. Menu item "DOSBox prompt" = the whole
                    dosbox/ directory as C:.
mac/basilisk2/      Mac + Sun image: a Mac ROM file (ROM) and disk images
mac/sheepshaver/    (*.dsk *.img *.hfv, CDs *.iso *.toast) are found
                    automatically; settings are in prefs.
mac/minivmac/       vMac.ROM (Macintosh Plus) and disk1.dsk, disk2.dsk ...
mac/share/          appears as the "Unix" disk in Basilisk II and SheepShaver
sparc/<name>/       Sun machine: disk.qcow2, CD *.iso, settings machine.conf
                    Ctrl+Alt+Backspace asks a Mac or Sun emulator to quit;
                    pressed twice, it ends it.
log/                86box.log + graphics.log from the last 86Box run,
                    gamma.log = colour table of the Intel graphics
ssh/                SSH host key; put public keys in authorized_keys
config/             emulator settings, sound volume
home/               home directory

86Box on-screen menu: Right Ctrl + F11
