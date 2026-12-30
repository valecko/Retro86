# Sestavovací prostředí pro Retro86 (Buildroot).
# Všechno velké (strom Buildrootu, výstupy, stažené soubory, ccache) je
# v pojmenovaném volume Dockeru připojeném na /work, ne na disku Windows:
# Buildroot potřebuje souborový systém rozlišující velikost písmen a se
# symlinky a je tam mnohonásobně rychlejší.
FROM debian:trixie-slim

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    FORCE_UNSAFE_CONFIGURE=1

RUN apt-get update && apt-get install -y --no-install-recommends \
        bash bc binutils build-essential bzip2 ca-certificates cpio diffutils \
        file findutils g++ gcc git gzip libncurses-dev make patch perl \
        python3 rsync sed tar unzip wget which xz-utils zstd \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /work
