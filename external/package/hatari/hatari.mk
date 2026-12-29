################################################################################
#
# hatari
#
################################################################################

HATARI_VERSION = 2.6.1
HATARI_SITE = $(call github,hatari,hatari,v$(HATARI_VERSION))
HATARI_LICENSE = GPL-2.0+
HATARI_LICENSE_FILES = gpl.txt
HATARI_DEPENDENCIES = sdl2 zlib libpng
HATARI_SUPPORTS_IN_SOURCE_BUILD = NO

HATARI_EMUTOS = emutos-512k-1.4
HATARI_EXTRA_DOWNLOADS = https://downloads.sourceforge.net/project/emutos/emutos/1.4/$(HATARI_EMUTOS).zip

# Its internal libraries go into the program, only that one is installed
HATARI_CONF_OPTS = \
	-DBUILD_SHARED_LIBS=OFF \
	-DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
	-DCMAKE_DISABLE_FIND_PACKAGE_X11=ON \
	-DCMAKE_DISABLE_FIND_PACKAGE_Readline=ON \
	-DCMAKE_DISABLE_FIND_PACKAGE_PortMidi=ON \
	-DCMAKE_DISABLE_FIND_PACKAGE_Capstone=ON
HATARI_MAKE_OPTS = hatari

# Only the program and EmuTOS (Czech and US), not the Python interface
define HATARI_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(HATARI_BUILDDIR)/src/hatari $(TARGET_DIR)/usr/bin/hatari
	mkdir -p $(TARGET_DIR)/usr/share/hatari
	unzip -o -j -d $(TARGET_DIR)/usr/share/hatari $(HATARI_DL_DIR)/$(HATARI_EMUTOS).zip \
		'*/etos512us.img' '*/etos512cz.img'
	ln -sf etos512us.img $(TARGET_DIR)/usr/share/hatari/tos.img
endef

$(eval $(cmake-package))
