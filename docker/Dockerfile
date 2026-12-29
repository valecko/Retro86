# Build environment for Retro86 (Buildroot).
# Everything heavy (Buildroot tree, output, downloads, ccache) lives in the
# named Docker volume mounted at /work, not on the Windows filesystem:
# Buildroot needs a case-sensitive filesystem with symlinks and is many times
# faster there.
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
