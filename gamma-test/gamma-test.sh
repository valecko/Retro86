#!/bin/sh
# Zkouška opravy barev pro současný image. Tento soubor a "retro-gamma" zkopírujte do
# \\<IP>\data\ a v menu "Command line" spusťte:   sh /data/gamma-test.sh
# Potom napište "exit" a spusťte 86Box. Log je \\<IP>\data\log\gamma.log
mkdir -p /data/log
cp /data/retro-gamma /tmp/retro-gamma && chmod +x /tmp/retro-gamma
/tmp/retro-gamma -d >/data/log/gamma.log 2>&1
rc=$?
sync
grep -vE '^[0-9a-f]{6} ' /data/log/gamma.log
if [ $rc = 0 ]; then echo "OK - type: exit, then start 86Box"; else echo "FAILED"; fi
