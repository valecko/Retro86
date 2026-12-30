################################################################################
#
# iir1
#
################################################################################

IIR1_VERSION = 1.9.3
IIR1_SITE = $(call github,berndporr,iir1,$(IIR1_VERSION))
IIR1_LICENSE = MIT
IIR1_LICENSE_FILES = COPYING
IIR1_INSTALL_STAGING = YES
# test/ a demo/ se sestavují vždy (malé, neinstalují se)
# CMakeLists.txt chce CMake < 3.5, což CMake 4 odmítá
IIR1_CONF_OPTS = -DCMAKE_POLICY_VERSION_MINIMUM=3.5

$(eval $(cmake-package))
