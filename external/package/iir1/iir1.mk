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
# test/ and demo/ are always built (small, not installed)
# CMakeLists.txt asks for CMake < 3.5, which CMake 4 refuses
IIR1_CONF_OPTS = -DCMAKE_POLICY_VERSION_MINIMUM=3.5

$(eval $(cmake-package))
