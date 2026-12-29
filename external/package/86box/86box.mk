################################################################################
#
# 86box
#
################################################################################

86BOX_VERSION = 6.0
86BOX_SITE = $(call github,86Box,86Box,v$(86BOX_VERSION))
86BOX_LICENSE = GPL-2.0+
86BOX_LICENSE_FILES = COPYING
86BOX_DEPENDENCIES = \
	host-pkgconf host-qt6tools host-wayland \
	qt6base qt6wayland xlib_libX11 xlib_libXi libevdev libxkbcommon \
	extra-cmake-modules wayland wayland-protocols \
	sdl2 freetype libpng slirp libsndfile openal

# Qt6 interface. Linguist (lrelease) runs on the host; ECM lives in staging
# and enables the Wayland mouse capture.
86BOX_CONF_OPTS = \
	-DQT=ON \
	-DUSE_QT6=ON \
	-DQT_HOST_PATH=$(HOST_DIR) \
	-DQt6LinguistTools_DIR=$(HOST_DIR)/lib/cmake/Qt6LinguistTools \
	-DECM_DIR=$(STAGING_DIR)/usr/share/ECM/cmake \
	-DRELEASE=ON \
	-DDYNAREC=ON \
	-DOPENAL=ON \
	-DMUNT=ON \
	-DRTMIDI=OFF \
	-DDISCORD=OFF \
	-DSOUNDCANVAS=OFF \
	-DVNC=OFF \
	-DMINITRACE=OFF \
	-DGDBSTUB=OFF

ifeq ($(BR2_PACKAGE_86BOX_FLUIDSYNTH),y)
86BOX_DEPENDENCIES += fluidsynth
86BOX_CONF_OPTS += -DFLUIDSYNTH=ON
else
86BOX_CONF_OPTS += -DFLUIDSYNTH=OFF
endif

$(eval $(cmake-package))
