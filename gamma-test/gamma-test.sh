#!/bin/sh
# Colour fix test for the current image. Copy this file and "retro-gamma" to
# \\<IP>\data\ and run in the menu's "Command line":   sh /data/gamma-test.sh
# Then type "exit" and start 86Box. The log is \\<IP>\data\log\gamma.log
mkdir -p /data/log
cp /data/retro-gamma /tmp/retro-gamma && chmod +x /tmp/retro-gamma
/tmp/retro-gamma -d >/data/log/gamma.log 2>&1
rc=$?
sync
grep -vE '^[0-9a-f]{6} ' /data/log/gamma.log
if [ $rc = 0 ]; then echo "OK - type: exit, then start 86Box"; else echo "FAILED"; fi
