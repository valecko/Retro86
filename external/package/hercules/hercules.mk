################################################################################
#
# hercules
#
################################################################################

HERCULES_VERSION = 3.13
HERCULES_SOURCE = hercules_$(HERCULES_VERSION).orig.tar.gz
HERCULES_SITE = https://deb.debian.org/debian/pool/main/h/hercules
HERCULES_LICENSE = QPL-1.0
HERCULES_LICENSE_FILES = COPYRIGHT
HERCULES_DEPENDENCIES = bzip2 zlib

# Buildroot's libtool patch does not fit this version. Without it, "make install"
# links the libraries again, against /usr/lib of the build machine: skip that.
HERCULES_LIBTOOL_PATCH = NO
define HERCULES_NO_RELINK
	$(SED) 's/need_relink=yes/need_relink=no/' $(@D)/autoconf/ltmain.sh
endef
HERCULES_POST_PATCH_HOOKS += HERCULES_NO_RELINK

HERCULES_CFLAGS = $(TARGET_CFLAGS) -std=gnu17 -fno-strict-aliasing
HERCULES_CONF_ENV = CFLAGS="$(HERCULES_CFLAGS)"
HERCULES_CONF_OPTS = \
	--disable-nls \
	--enable-optimization="$(HERCULES_CFLAGS)" \
	--enable-cckd-bzip2=yes \
	--enable-het-bzip2=yes

# The Hercules inside TK4- asks for the library under this name
define HERCULES_BZIP2_NAME
	ln -sf libbz2.so.1.0 $(TARGET_DIR)/usr/lib/libbz2.so.1
endef
HERCULES_POST_INSTALL_TARGET_HOOKS += HERCULES_BZIP2_NAME

$(eval $(autotools-package))
