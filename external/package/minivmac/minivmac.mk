################################################################################
#
# minivmac
#
################################################################################

MINIVMAC_VERSION = 6860a9a7f372c461b25dc42974b191a453ebcfb2
MINIVMAC_SITE = $(call github,minivmac,minivmac,$(MINIVMAC_VERSION))
MINIVMAC_LICENSE = GPL-2.0
MINIVMAC_LICENSE_FILES = COPYING.txt
MINIVMAC_DEPENDENCIES = sdl2

# Stroj se určuje při sestavení nástrojem setup, který běží na hostiteli
# a vypíše skript, který vytvoří Makefile. Macintosh Plus, 4 MB, obraz
# zdvojnásobený (512x342 -> 1024x684), celá obrazovka.
define MINIVMAC_CONFIGURE_CMDS
	cd $(@D) && $(HOSTCC) -w -o setup_t setup/tool.c && \
		./setup_t -n minivmac -t lx64 -api sd2 -m Plus \
			-magnify 1 -mf 2 -fullscreen 1 -var-fullscreen 1 \
			-sound 1 -speed z > setup.sh && \
		sh ./setup.sh
	$(SED) 's%^\([[:space:]]*\)gcc %\1$$(CC) $$(CPPFLAGS) %; s%^\([[:space:]]*\)strip %\1$$(STRIP) %' $(@D)/Makefile
endef

define MINIVMAC_BUILD_CMDS
	$(TARGET_MAKE_ENV) $(MAKE) -C $(@D) \
		CC="$(TARGET_CC) $(TARGET_CFLAGS)" STRIP="$(TARGET_STRIP)" \
		CPPFLAGS="`$(STAGING_DIR)/usr/bin/sdl2-config --cflags`"
endef

define MINIVMAC_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/minivmac $(TARGET_DIR)/usr/bin/minivmac
endef

$(eval $(generic-package))
