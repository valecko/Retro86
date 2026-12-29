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
HERCULES_DEPENDENCIES = zlib

HERCULES_CFLAGS = $(TARGET_CFLAGS) -std=gnu17 -fno-strict-aliasing
HERCULES_CONF_ENV = CFLAGS="$(HERCULES_CFLAGS)"
HERCULES_CONF_OPTS = \
	--disable-nls \
	--enable-optimization="$(HERCULES_CFLAGS)" \
	--enable-cckd-bzip2=no \
	--enable-het-bzip2=no

$(eval $(autotools-package))
