#!/bin/sh
# Nejdřív společné kroky, potom vlastní soubory tohoto profilu.
set -eu
TARGET_DIR=$1
DIR=$(cd "$(dirname "$0")" && pwd)
sh "$DIR/../retro86/post-build.sh" "$@"

chmod 0755 "$TARGET_DIR/usr/bin/retro-launcher" "$TARGET_DIR/etc/init.d/S45vbox" \
           "$TARGET_DIR/etc/retro/xsession"

# X spouští launcher
rm -f "$TARGET_DIR/etc/init.d/S40xorg"

# Openbox: VirtualBox Manager vyplní celou obrazovku
RC=$TARGET_DIR/etc/xdg/openbox/rc.xml
grep -q 'VirtualBox Manager' "$RC" || sed -i \
    's#^</applications>#  <application class="VirtualBox*" type="normal"><maximized>yes</maximized></application>\n  <!-- VirtualBox Manager -->\n</applications>#; s#^  *</applications>#  <application class="VirtualBox*" type="normal"><maximized>yes</maximized></application>\n  <!-- VirtualBox Manager -->\n  </applications>#' "$RC"
grep -q 'VirtualBox Manager' "$RC"

# Nastavení ostatních profilů
rm -f "$TARGET_DIR"/etc/retro/dosbox*.conf "$TARGET_DIR"/etc/retro/emulators.sh \
      "$TARGET_DIR"/etc/retro/*.prefs "$TARGET_DIR"/etc/retro/sparc-machine.conf
