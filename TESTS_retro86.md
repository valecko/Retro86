# Testy: společné části

## Zrychlení myši (`MOUSE_SPEED`)

Po změně patche `external/patches-mac-sun/sdl2/0002-evdev-mouse-acceleration.patch`, verze SDL2 nebo
funkce `on_fb` zopakovat oba testy.

### Výpočet: `tests/retro86/mouse-accel-test.sh`

- Datum: 2026-12-30. Výsledek: **OK**. Kde: kontejner `retro86-builder`.
- Spuštění z kořene projektu: `sh tests/retro86/mouse-accel-test.sh`
- Pomalý pohyb 1x, střední (5 kroků za 8 ms) 1,9x a rychlý 3x při `MOUSE_SPEED=3`; hodnota 1 = vypnuto.
  Stejně pro myš s frekvencí 125 i 1000 Hz.

### V image: `tests/retro86/qemu-mouse.py`

- Datum: 2026-12-30. Výsledek: **ČÁSTEČNĚ** (chybí Sun a skutečný stroj). Kde: QEMU bez KVM, image `core2`.
- Spuštění v kontejneru `retro86-net` (viz hlavička skriptu), s parametry
  `-vga std -usb -device usb-mouse` a `CPU=core2duo`. Volba v menu = první písmeno, např.
  `170~text:a@@173~ret` je Hatari. Plocha Basilisk II naběhne asi za 160 s, SheepShaver do 580 s,
  Mini vMac do 570 s od volby v menu.
- Rychle = 10x (20, 10) po 10 ms, pomalu = 100x (1, 0) po 20 ms, vždy z levého horního rohu:

| Emulátor | Rychle, vodorovně (myš 200) | Pomalu (myš 100) |
|---|---|---|
| Hatari (EmuTOS, střední rozlišení) | asi 600 bodů | asi 100 bodů |
| Hatari, `MOUSE_SPEED=1` | asi 200 bodů | asi 80 bodů |
| Basilisk II | asi 570 bodů | asi 100 bodů |
| SheepShaver | asi 600 bodů | asi 100 bodů |
| Mini vMac | až k pravému okraji (přes 1000 bodů), svisle asi 270 | asi 100 bodů |
