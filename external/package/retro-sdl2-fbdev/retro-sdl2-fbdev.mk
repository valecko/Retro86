# Not a package of its own: Buildroot builds SDL2 without the driver that
# patches-mac-sun/sdl2 extends, so switch it on for the profile that asks.
ifeq ($(BR2_PACKAGE_RETRO_SDL2_FBDEV),y)
SDL2_CONF_OPTS += --enable-video-dummy
endif
