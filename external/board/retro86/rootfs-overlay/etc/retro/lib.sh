# Shared functions for the Retro86 scripts (sourced, not executed)

RETRO_RUN=/run/retro
RETRO_CONF=$RETRO_RUN/retro.conf

# Device with the given filesystem label
retro_by_label() {
    blkid | sed -n "s/^\([^:]*\):.* LABEL=\"$1\".*/\1/p" | head -n 1
}

# Loads /boot/retro.conf (written on Windows: strip CR, allow only NAME=value lines)
retro_load_conf() {
    if [ ! -f "$RETRO_CONF" ]; then
        mkdir -p "$RETRO_RUN"
        if [ -f /boot/retro.conf ]; then
            tr -d '\r' < /boot/retro.conf \
                | grep -E '^[A-Z_][A-Z0-9_]*=[^`$;|&<>]*$' > "$RETRO_CONF"
        else
            : > "$RETRO_CONF"
        fi
    fi
    . "$RETRO_CONF"
}

# Environment for the emulators: everything persistent lives on /data
retro_env() {
    export HOME=/data/home
    export XDG_CONFIG_HOME=/data/config
    export XDG_DATA_HOME=/data/share
    export SDL_AUDIODRIVER=alsa
    if [ -e /usr/lib/libSDL2-2.0.so.0 ]; then
        export SDL_VIDEODRIVER=kmsdrm
    else
        # SDL 1.2 (DOSBox 0.74-3 image): straight to the framebuffer
        export SDL_VIDEODRIVER=fbcon
        export SDL_FBDEV=/dev/fb0
        export SDL_MOUSEDEV=/dev/input/mice
        export SDL_MOUSEDRV=IMPS2
    fi
    export TERM=linux
    # GL_DRIVER=software in retro.conf: skip the GPU driver, render with
    # llvmpipe/softpipe (for when the hardware driver misbehaves)
    if [ "$GL_DRIVER" = software ]; then
        export MESA_LOADER_DRIVER_OVERRIDE=kms_swrast
    fi
}
