#!/bin/sh
# Linux/macOS equivalent of build.ps1
set -eu
ROOT=$(cd "$(dirname "$0")" && pwd)
docker build -q -t retro86-builder "$ROOT/docker" >/dev/null
mkdir -p "$ROOT/images"
TTY=-i; [ -t 0 ] && [ -t 1 ] && TTY=-it
exec docker run --rm $TTY \
    -v retro86-work:/work \
    -v "$ROOT:/src" \
    -v "$ROOT/images:/out" \
    retro86-builder bash /src/scripts/br.sh "$@"
