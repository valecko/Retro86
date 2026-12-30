################################################################################
#
# asio (samostatné, jen hlavičky)
#
################################################################################

ASIO_VERSION = 1.36.0
ASIO_SITE = $(call github,chriskohlhoff,asio,asio-$(subst .,-,$(ASIO_VERSION)))
ASIO_LICENSE = BSL-1.0
ASIO_LICENSE_FILES = asio/LICENSE_1_0.txt
ASIO_INSTALL_STAGING = YES
ASIO_INSTALL_TARGET = NO

define ASIO_INSTALL_STAGING_CMDS
	mkdir -p $(STAGING_DIR)/usr/include $(STAGING_DIR)/usr/lib/pkgconfig
	cp -a $(@D)/asio/include/asio $(@D)/asio/include/asio.hpp \
		$(STAGING_DIR)/usr/include/
	printf 'prefix=/usr\nincludedir=$${prefix}/include\n\nName: asio\nDescription: Standalone Asio\nVersion: %s\nCflags: -I$${includedir}\n' \
		$(ASIO_VERSION) > $(STAGING_DIR)/usr/lib/pkgconfig/asio.pc
endef

$(eval $(generic-package))
