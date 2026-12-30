################################################################################
#
# virtualbox-bin
#
################################################################################

VIRTUALBOX_BIN_VERSION = 5.2.44
VIRTUALBOX_BIN_SITE = https://download.virtualbox.org/virtualbox/$(VIRTUALBOX_BIN_VERSION)
VIRTUALBOX_BIN_SOURCE = VirtualBox-$(VIRTUALBOX_BIN_VERSION)-139111-Linux_amd64.run
VIRTUALBOX_BIN_LICENSE = GPL-2.0
VIRTUALBOX_BIN_DEPENDENCIES = linux libxcrypt

VIRTUALBOX_BIN_DIR_TARGET = $(TARGET_DIR)/opt/VirtualBox
VIRTUALBOX_BIN_MODULES = vboxdrv vboxnetflt vboxnetadp

# V cílovém systému není potřeba: další rozhraní, SDK, příručky, zdrojové kódy modulů
VIRTUALBOX_BIN_REMOVE = \
	UserManual.pdf VirtualBox.chm sdk src dtrace vboxwebsrv webtest \
	VBoxPython*.so vboxshell.py VBoxSDL VBoxSDL.so VBoxAutostart \
	VBoxBalloonCtrl VBoxBugReport VBoxDTrace VBoxVolInfo icons installer \
	deffiles install.sh uninstall.sh routines.sh prerm-common.sh \
	postinst-common.sh check_module_dependencies.sh vbox*-service.sh \
	vboxdrv.sh VBox.sh VBoxSysInfo.sh virtualbox.desktop virtualbox.xml \
	blacklist-vboxpci.conf rdesktop-vrdp* load.sh loadall.sh

define VIRTUALBOX_BIN_EXTRACT_CMDS
	rm -rf $(@D)/run $(@D)/vbox
	sh $(VIRTUALBOX_BIN_DL_DIR)/$(VIRTUALBOX_BIN_SOURCE) \
		--noexec --keep --target $(@D)/run >/dev/null
	mkdir -p $(@D)/vbox
	tar xjf $(@D)/run/VirtualBox.tar.bz2 -C $(@D)/vbox
	rm -f $(@D)/run/VirtualBox.tar.bz2
	cp $(VIRTUALBOX_BIN_PKGDIR)/libcrypt-shim.c $(VIRTUALBOX_BIN_PKGDIR)/libcrypt-shim.map $(@D)/
endef

define VIRTUALBOX_BIN_BUILD_CMDS
	$(foreach m,$(VIRTUALBOX_BIN_MODULES), \
		$(if $(filter-out vboxdrv,$(m)),cp $(@D)/vbox/src/vboxhost/vboxdrv/Module.symvers \
			$(@D)/vbox/src/vboxhost/$(m)/ &&) \
		$(LINUX_MAKE_ENV) $(MAKE) -C $(LINUX_DIR) $(LINUX_MAKE_FLAGS) \
			KERN_DIR=$(LINUX_DIR) KERN_VER=$(LINUX_VERSION_PROBED) \
			BUILD_TARGET_ARCH=amd64 \
			M=$(@D)/vbox/src/vboxhost/$(m) modules
	)
	$(TARGET_CC) $(TARGET_CFLAGS) $(TARGET_LDFLAGS) -shared -fPIC \
		-Wl,-soname,libcrypt.so.1 \
		-Wl,--version-script=$(@D)/libcrypt-shim.map \
		-o $(@D)/libcrypt.so.1 $(@D)/libcrypt-shim.c -ldl
endef

define VIRTUALBOX_BIN_INSTALL_TARGET_CMDS
	rm -rf $(VIRTUALBOX_BIN_DIR_TARGET)
	mkdir -p $(VIRTUALBOX_BIN_DIR_TARGET) $(TARGET_DIR)/etc/vbox
	cp -a $(@D)/vbox/. $(VIRTUALBOX_BIN_DIR_TARGET)/
	cd $(VIRTUALBOX_BIN_DIR_TARGET) && rm -rf $(VIRTUALBOX_BIN_REMOVE)
	chown -R 0:0 $(VIRTUALBOX_BIN_DIR_TARGET) 2>/dev/null || true
	chmod -R go-w $(VIRTUALBOX_BIN_DIR_TARGET)
	$(INSTALL) -D -m 0755 $(@D)/libcrypt.so.1 $(TARGET_DIR)/usr/lib/libcrypt.so.1
	$(foreach m,$(VIRTUALBOX_BIN_MODULES), \
		$(INSTALL) -D -m 0644 $(@D)/vbox/src/vboxhost/$(m)/$(m).ko \
			$(TARGET_DIR)/lib/modules/$(LINUX_VERSION_PROBED)/misc/$(m).ko
	)
	ln -sf /opt/VirtualBox/VBoxManage $(TARGET_DIR)/usr/bin/VBoxManage
	ln -sf /opt/VirtualBox/VBoxHeadless $(TARGET_DIR)/usr/bin/VBoxHeadless
	$(INSTALL) -D -m 0644 $(VIRTUALBOX_BIN_PKGDIR)/60-vboxusb.rules \
		$(TARGET_DIR)/etc/udev/rules.d/60-vboxusb.rules
endef

define VIRTUALBOX_BIN_USERS
	vboxusers -1 vboxusers -1 * - - - VirtualBox USB
endef

$(eval $(generic-package))
