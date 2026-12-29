################################################################################
#
# simh
#
################################################################################

SIMH_VERSION = v3.12-3
SIMH_SITE = $(call github,open-simh,simh,$(SIMH_VERSION))
SIMH_LICENSE = MIT-like
SIMH_LICENSE_FILES = scp.c

SIMH_SIMULATORS = pdp1 pdp7 pdp8 pdp10 pdp11 vax vax780 nova eclipse \
	hp2100 ibm1130 i1401 s3 altair altairz80

# The makefile takes the compiler as GCC and looks for optional libraries of
# the build machine: video and network are off, so none is used.
define SIMH_BUILD_CMDS
	$(TARGET_MAKE_ENV) $(MAKE) -C $(@D) GCC="$(TARGET_CC)" \
		NOVIDEO=1 NONETWORK=1 TESTS=0 $(SIMH_SIMULATORS)
endef

define SIMH_INSTALL_TARGET_CMDS
	$(foreach s,$(SIMH_SIMULATORS), \
		$(INSTALL) -D -m 0755 $(@D)/BIN/$(s) $(TARGET_DIR)/usr/lib/simh/$(s)
	)
endef

$(eval $(generic-package))
