# Není to samostatný balíček: Buildroot sestavuje SDL2 bez ovladače, který
# patches-mac-sun/sdl2 rozšiřuje, proto se zapíná pro profil, který o to požádá.
ifeq ($(BR2_PACKAGE_RETRO_SDL2_FBDEV),y)
SDL2_CONF_OPTS += --enable-video-dummy
endif
