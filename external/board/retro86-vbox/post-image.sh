#!/bin/bash
# The common image assembly with this profile's retro.conf, grub.cfg and README.
DIR=$(cd "$(dirname "$0")" && pwd)
export RETRO_CONF_DIR=$DIR
exec bash "$DIR/../retro86/post-image.sh" "$@"
