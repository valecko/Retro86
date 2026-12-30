################################################################################
#
# sheepshaver
#
################################################################################

# Stejný strom zdrojů jako basilisk2.mk
SHEEPSHAVER_VERSION = 1087827042c35d83b0098dd44c6bb04d92791519
SHEEPSHAVER_SITE = $(call github,kanjitalk755,macemu,$(SHEEPSHAVER_VERSION))
SHEEPSHAVER_SOURCE = macemu-$(SHEEPSHAVER_VERSION).tar.gz
SHEEPSHAVER_DL_SUBDIR = macemu
SHEEPSHAVER_LICENSE = GPL-2.0+
SHEEPSHAVER_LICENSE_FILES = SheepShaver/COPYING
SHEEPSHAVER_SUBDIR = SheepShaver/src/Unix
SHEEPSHAVER_DEPENDENCIES = host-pkgconf host-autoconf host-automake sdl2

SHEEPSHAVER_CONF_OPTS = \
	--enable-sdl-video --enable-sdl-audio --enable-jit --with-dgcc=precompiled \
	--without-gtk --without-esd --without-mon --without-x

# configure pro tyto testy spouští malé programy; odpovědi pro Linux na x86-64
SHEEPSHAVER_CONF_ENV = \
	ac_cv_file__dev_ptmx=yes \
	ac_cv_file__dev_ptc=no \
	ac_cv_have_byte_bitfields=yes \
	ac_cv_vm_protect_works=yes \
	ac_cv_mmap_anon=yes \
	ac_cv_mmap_anonymous=yes \
	ac_cv_mprotect_works=yes \
	ac_cv_signal_need_reinstall=no \
	ac_cv_sigaction_need_reinstall=no \
	ac_cv_have_mach_exceptions=no \
	ac_cv_have_win32_exceptions=no \
	ac_cv_have_extended_signals=yes \
	ac_cv_have_skip_instruction=yes \
	ac_cv_path_SDL2_CONFIG=$(STAGING_DIR)/usr/bin/sdl2-config

# "make links" převezme soubory společné s Basiliskem II
define SHEEPSHAVER_AUTOGEN
	$(MAKE) -C $(@D)/SheepShaver links
	cd $(@D)/$(SHEEPSHAVER_SUBDIR) && NO_CONFIGURE=1 PATH=$(BR_PATH) ./autogen.sh
endef
SHEEPSHAVER_PRE_CONFIGURE_HOOKS += SHEEPSHAVER_AUTOGEN

SHEEPSHAVER_MAKE = $(MAKE1)

define SHEEPSHAVER_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/$(SHEEPSHAVER_SUBDIR)/SheepShaver $(TARGET_DIR)/usr/bin/SheepShaver
endef

$(eval $(autotools-package))
