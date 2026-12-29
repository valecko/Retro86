################################################################################
#
# c3270
#
################################################################################

C3270_VERSION = 4.5ga6
C3270_SITE = $(call github,pmattes,x3270,$(C3270_VERSION))
C3270_LICENSE = BSD-3-Clause
C3270_LICENSE_FILES = LICENSE.md
C3270_DEPENDENCIES = ncurses host-python3
# The other programs of the suite would need X11, Tcl or OpenSSL
C3270_CONF_OPTS = \
	--enable-c3270 --disable-x3270 --disable-s3270 --disable-b3270 \
	--disable-tcl3270 --disable-pr3287 --disable-x3270if \
	--disable-playback --disable-mitm --with-readline=no
C3270_MAKE = $(MAKE1)

define C3270_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 `find $(@D)/obj -name c3270 -type f` $(TARGET_DIR)/usr/bin/c3270
endef

$(eval $(autotools-package))
