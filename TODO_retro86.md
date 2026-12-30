# TODO: společné části

## Nové funkce

## Chyby

- 2026-12-30: ve výsledném `.config` jádra profilu `core2` chybí proti `linux.fragment` čtyři volby:
  `SND_PCM=y`, `SND_HDA_CODEC_GENERIC`, `HID_PLAYSTATION`, `HID_LOGITECH`. Příčina nezjištěna, může
  se týkat zvuku.

## Doporučení

- 2026-12-30: image `core2` vyzkoušet na OptiPlexu 330 (GMA 3100): obraz, zvuk, DOSBox na framebufferu.
  Zatím běžel jen v QEMU, zvuk se nezkoušel vůbec.
- 2026-12-30: Hatari: vyzkoušet menu F12 a TOS 1.04, 2.06, 3.06 a 4.04. Ověřený je jen EmuTOS.
- 2026-12-30: Solaris 2.6, SunOS 4.1.4 a NetBSD: ověřil se jen start jádra z CD, ne instalace.
- 2026-12-30: vyzkoušet zrychlení myši (`MOUSE_SPEED=3`) na skutečném stroji a v Sunu
  (OpenWindows, CDE). V QEMU se ověřily jen Hatari a emulátory Maců.
- 2026-12-30: Mini vMac je při rychlém pohybu rychlejší než ostatní, nejspíš kvůli vlastnímu zrychlení
  v systému Macu. Pokud to vadí, nastavit mu menší hodnotu zvlášť.

## Optimalizace
