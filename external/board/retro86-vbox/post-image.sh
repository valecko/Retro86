#!/bin/bash
# Společné sestavení image s retro.conf, grub.cfg a README tohoto profilu.
DIR=$(cd "$(dirname "$0")" && pwd)
export RETRO_CONF_DIR=$DIR
exec bash "$DIR/../retro86/post-image.sh" "$@"
