# Společné funkce skriptů Retro86 (načítají se přes source, nespouštějí se)

RETRO_RUN=/run/retro
RETRO_CONF=$RETRO_RUN/retro.conf

# Zařízení s danou jmenovkou souborového systému
retro_by_label() {
    blkid | sed -n "s/^\([^:]*\):.* LABEL=\"$1\".*/\1/p" | head -n 1
}

# Načte /boot/retro.conf (psaný ve Windows: odstranit CR, povolit jen řádky NAZEV=hodnota)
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

# Prostředí pro emulátory: vše trvalé je na /data
retro_env() {
    export HOME=/data/home
    export XDG_CONFIG_HOME=/data/config
    export XDG_DATA_HOME=/data/share
    export SDL_AUDIODRIVER=alsa
    if [ -e /usr/lib/libSDL2-2.0.so.0 ]; then
        export SDL_VIDEODRIVER=kmsdrm
    else
        # SDL 1.2 (image s DOSBoxem 0.74-3): přímo na framebuffer
        export SDL_VIDEODRIVER=fbcon
        export SDL_FBDEV=/dev/fb0
        export SDL_MOUSEDEV=/dev/input/mice
        export SDL_MOUSEDRV=IMPS2
    fi
    export TERM=linux
    # GL_DRIVER=software v retro.conf: vynechat ovladač grafiky, kreslit přes
    # llvmpipe/softpipe (když hardwarový ovladač zlobí)
    if [ "$GL_DRIVER" = software ]; then
        export MESA_LOADER_DRIVER_OVERRIDE=kms_swrast
    fi
}
