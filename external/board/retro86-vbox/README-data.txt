Retro86 VirtualBox - RETRO_DATA partition
=========================================

virtualbox/vms/<name>/  one directory per machine: <name>.vbox + disk images.
                    A machine copied here (from VirtualBox 5.2 or older) is
                    registered when VirtualBox next starts from the menu.
virtualbox/iso/     installation CDs and floppies
virtualbox/config/  VirtualBox settings
log/                virtualbox.log, Xorg.0.log, graphics.log from the last run
ssh/                SSH host key; put public keys in authorized_keys

The CPU has no VT-x, so VirtualBox runs guests in raw mode: 32-bit systems
only, one virtual CPU. Release the mouse and keyboard: Right Ctrl.
Leave full screen: Right Ctrl + F.
