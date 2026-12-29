################################################################################
#
# 86box-roms
#
################################################################################

# Keep in step with 86BOX_VERSION (86box.mk): the ROM set is tagged per release
86BOX_ROMS_VERSION = 6.0
86BOX_ROMS_SITE = $(call github,86Box,roms,v$(86BOX_ROMS_VERSION))
86BOX_ROMS_LICENSE = Proprietary (firmware of the original manufacturers)

define 86BOX_ROMS_INSTALL_TARGET_CMDS
	mkdir -p $(TARGET_DIR)/usr/share/86Box/roms
	cp -a $(@D)/. $(TARGET_DIR)/usr/share/86Box/roms/
	cd $(TARGET_DIR)/usr/share/86Box/roms && \
		rm -rf .git .github .gitattributes .gitignore README.md LICENSE*
endef

$(eval $(generic-package))
