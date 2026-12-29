################################################################################
#
# retro-gamma
#
################################################################################

RETRO_GAMMA_VERSION = 1
RETRO_GAMMA_SITE = $(BR2_EXTERNAL_RETRO86_PATH)/package/retro-gamma
RETRO_GAMMA_SITE_METHOD = local

define RETRO_GAMMA_BUILD_CMDS
	$(TARGET_CC) $(TARGET_CFLAGS) $(TARGET_LDFLAGS) -Wall \
		-o $(@D)/retro-gamma $(@D)/retro-gamma.c
endef

define RETRO_GAMMA_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/retro-gamma $(TARGET_DIR)/usr/bin/retro-gamma
endef

$(eval $(generic-package))
