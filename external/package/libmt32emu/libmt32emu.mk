################################################################################
#
# libmt32emu
#
################################################################################

LIBMT32EMU_VERSION = 2.7.1
LIBMT32EMU_SOURCE = libmt32emu_$(subst .,_,$(LIBMT32EMU_VERSION)).tar.gz
LIBMT32EMU_SITE = https://github.com/munt/munt/archive
LIBMT32EMU_SUBDIR = mt32emu
LIBMT32EMU_LICENSE = LGPL-2.1+
LIBMT32EMU_LICENSE_FILES = mt32emu/COPYING.LESSER.txt
LIBMT32EMU_INSTALL_STAGING = YES
# CMakeLists.txt asks for CMake < 3.5, which CMake 4 refuses
LIBMT32EMU_CONF_OPTS = -Dlibmt32emu_SHARED=ON -DCMAKE_POLICY_VERSION_MINIMUM=3.5

$(eval $(cmake-package))
