################################################################################
#
# dosbox-staging
#
################################################################################

# Upstream builds with CMake since 0.83; the meson files in the tree are stale.
DOSBOX_STAGING_VERSION = 0.83.1
DOSBOX_STAGING_SITE = $(call github,dosbox-staging,dosbox-staging,v$(DOSBOX_STAGING_VERSION))
DOSBOX_STAGING_LICENSE = GPL-2.0+
DOSBOX_STAGING_LICENSE_FILES = LICENSE
DOSBOX_STAGING_DEPENDENCIES = \
	host-pkgconf sdl2 sdl2_image opusfile libpng zlib \
	iir1 libmt32emu fluidsynth speexdsp alsa-lib

DOSBOX_STAGING_CONF_OPTS = \
	-DOPT_TESTS=OFF \
	-DOPT_DOCUMENTATION=OFF \
	-DOPT_OPENGL=ON \
	-DOPT_MT32EMU=ON \
	-DOPT_MANYMOUSE=OFF \
	-DOPT_XINPUT=OFF \
	-DOPT_DEBUGGER=OFF \
	-DUSE_SYSTEM_LIBS=ON

# sdl2_image is built with autotools, whose generated CMake config hardcodes
# exec_prefix "/usr" (the host's /usr/lib instead of the staging directory).
define DOSBOX_STAGING_FIX_SDL2_IMAGE_CMAKE
	$(SED) 's|^set(exec_prefix "/usr")$$|set(exec_prefix "$${prefix}")|' \
		$(STAGING_DIR)/usr/lib/cmake/SDL2_image/sdl2_image-config.cmake
endef
DOSBOX_STAGING_PRE_CONFIGURE_HOOKS += DOSBOX_STAGING_FIX_SDL2_IMAGE_CMAKE

# Desktop integration files are useless in a kiosk image
define DOSBOX_STAGING_REMOVE_DESKTOP_FILES
	rm -rf $(TARGET_DIR)/usr/share/applications/org.dosbox_staging.* \
		$(TARGET_DIR)/usr/share/metainfo/org.dosbox_staging.* \
		$(TARGET_DIR)/usr/share/icons/hicolor/*/apps/org.dosbox_staging.*
endef
DOSBOX_STAGING_POST_INSTALL_TARGET_HOOKS += DOSBOX_STAGING_REMOVE_DESKTOP_FILES

$(eval $(cmake-package))
