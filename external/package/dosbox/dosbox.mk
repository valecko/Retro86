################################################################################
#
# dosbox
#
################################################################################

DOSBOX_VERSION = 0.74-3
DOSBOX_SITE = https://downloads.sourceforge.net/project/dosbox/dosbox/$(DOSBOX_VERSION)
DOSBOX_LICENSE = GPL-2.0+
DOSBOX_LICENSE_FILES = COPYING
DOSBOX_DEPENDENCIES = sdl

# Bez OpenGL: SDL 1.2 běží na fbcon. Zdrojové kódy z roku 2019 jsou starší než
# C++17 (klíčové slovo register), proto překlad jako C++14.
DOSBOX_CONF_ENV = \
	SDL_CONFIG=$(STAGING_DIR)/usr/bin/sdl-config \
	CXXFLAGS="$(TARGET_CXXFLAGS) -std=gnu++14"
DOSBOX_CONF_OPTS = \
	--with-sdl-prefix=$(STAGING_DIR)/usr \
	--disable-opengl \
	--enable-core-inline \
	--enable-dynamic-core \
	--enable-dynamic-x86 \
	--enable-fpu-x86

ifeq ($(BR2_PACKAGE_ALSA_LIB),y)
DOSBOX_DEPENDENCIES += alsa-lib
DOSBOX_CONF_OPTS += --enable-alsa-midi
else
DOSBOX_CONF_OPTS += --disable-alsa-midi
endif

ifeq ($(BR2_PACKAGE_LIBPNG),y)
DOSBOX_DEPENDENCIES += libpng
endif

ifeq ($(BR2_PACKAGE_SDL_NET),y)
DOSBOX_DEPENDENCIES += sdl_net
endif

$(eval $(autotools-package))
