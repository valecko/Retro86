# Retro86

Minimální startovací image pro **86Box** a **DOSBox Staging** ve stylu Batocery.
Cílový hardware: **Dell OptiPlex 330 / 360 / 780** (Core 2, Intel GMA 3100/4500, BIOS).
Zapíšete ho na USB disk nebo SSD, spustíte a objeví se menu, ze kterého se otevře správce strojů 86Boxu.

- **Buildroot 2026.02.3 (LTS)**: init z BusyBoxu, eudev, Linux 6.19, Mesa, ALSA
- **86Box v6.0 s úplným rozhraním Qt6** (správce strojů, všechna nastavení) v kioskovém kompozitoru **cage** (Wayland)
- **DOSBox Staging v0.83.1** (SDL2 přímo na KMS/DRM), MT-32 a FluidSynth
- **Síť**: DHCP, **Samba** `\\<IP>\data` (ksmbd v jádře), **FTP** (busybox ftpd), **SSH** (Dropbear)
- Bez X serveru, systemd, LLVM a desktopu

## Rozvržení disku

| Oddíl | Obsah | Připojení |
|---|---|---|
| MBR + 1 MiB | GRUB pro BIOS | – |
| p1 FAT32 `RETRO_BOOT` (768 MB) | `boot/bzImage`, `boot/initrd.gz`, **`boot/rootfs.squashfs`**, `retro.conf`, GRUB, `EFI/` | `/boot` **jen pro čtení** |
| p2 `RETRO_DATA` | `86box/roms`, `86box/vms/<název>`, `dosbox/<název>`, `config`, `home` | `/data` |

Stejně jako u Batocery se `RETRO_DATA` **naformátuje při prvním startu** na zbytek disku. Souborový systém
se volí v `retro.conf` **ještě před prvním startem** pomocí `DATA_FS`:

| `DATA_FS` | Výhody | Nevýhody |
|---|---|---|
| **`ext4`** (výchozí) | nejodolnější proti výpadku napájení (`data=journal` + fsck při startu) | Windows ho nepřečtou (použijte Sambu/FTP) |
| `btrfs` | snapshoty, kontrolní součty, po výpadku konzistentní | disky virtuálních strojů se fragmentují (copy-on-write), na Core 2 pomalejší |
| `exfat` | čitelný přímo ve Windows | bez žurnálu: výpadek může poškodit právě zapisované soubory |

Pozdější změna: smažte oddíl 2 (např. přes `wipefs -a`). Při dalším startu se znovu naformátuje.

### Proč přežije tvrdé vypnutí

1. Initramfs připojí `rootfs.squashfs` jen pro čtení a navrch dá **overlay v tmpfs**. Změny systému
   existují jen v RAM. **Na RETRO_BOOT se nikdy nic nezapisuje.**
2. Zapisuje se jen do `/data` (ext4 `data=journal`, `e2fsck -p` při každém startu).
3. Souborový systém *uvnitř* emulovaného disku (FAT v DOSu/Win9x) se při výpadku poškodit může,
   stejně jako na skutečném PC. Ochrana: rozdílové disky VHD v 86Boxu nebo zálohy přes Sambu.

## Síť

- DHCP běží na pozadí, takže chybějící kabel start nezdrží. IP adresa je vidět v menu.
- **Samba:** `\\<IP>\data`, uživatel **retro**, heslo z `retro.conf` (`PASSWORD`, výchozí `retro`).
  Windows 10/11 blokují přístup hosta, proto je potřeba uživatelský účet.
- **FTP:** `ftp://<IP>`, stejný uživatel, kořen serveru = `/data`.
- **SSH:** `ssh root@<IP>` (nebo `retro`), stejné heslo, nebo veřejné klíče v `\\<IP>\data\ssh\authorized_keys`.
  Klíč serveru je ve stejném adresáři, takže restart přežije. Soubory kopírujte přes `scp -O`.
- Konzole: **Ctrl+Alt+F2**, uživatel `root` nebo `retro`, stejné heslo.
- Všechno se dá vypnout v `retro.conf` (`NETWORK=off`, `SMB=no`, `FTP=no`, `SSH=no`).
  FTP posílá heslo nešifrovaně: hodí se jen do domácí sítě.

## Sestavení (Windows + Docker Desktop)

```powershell
.\build.ps1
```

První sestavení trvá zhruba 1,5–2,5 hodiny (toolchain, Qt6, Mesa, jádro; LLVM není potřeba).
Další díky ccache trvají minuty. Výsledkem je `images\retro86.img`. Zapište ho
v balenaEtcheru nebo v Rufusu (režim DD).

Buildroot, výstupy sestavení, stažené soubory i ccache jsou ve volume Dockeru `retro86-work`.

```powershell
.\build.ps1 menuconfig          # výběr balíčků
.\build.ps1 savedefconfig       # uloží výběr zpět do external/configs/
.\build.ps1 linux-menuconfig    # jádro (trvalé změny patří do board/retro86/linux.fragment)
.\build.ps1 86box-dirclean      # sestaví jeden balíček úplně znovu
.\build.ps1 shell               # shell v kontejneru (/work/output)
```

### Image jen s DOSBoxem pro Atom (Zotac ZBOX SD-ID12)

```powershell
.\build.ps1 -Profile dosbox-atom    # -> images\retro86-dosbox-atom.img
```

Defconfig `external/configs/retro86_dosbox_atom_defconfig` se sestavuje do vlastního výstupního adresáře
(`/work/output-dosbox-atom`), takže neovlivní image pro 86Box. `-Profile` přijímají i ostatní
příkazy (`.\build.ps1 -Profile dosbox-atom menuconfig`).

- **Procesor:** `bonnell` (Atom D525 a další Atomy první generace: SSSE3, bez SSE4), 64 bitů.
- **Grafika:** Mesa s LLVM, takže obsahuje hardwarový ovladač `i915` pro GMA 3150 a
  `llvmpipe` jako softwarovou náhradu (`GL_DRIVER=software` v `retro.conf`). LLVM prodlouží první
  sestavení asi o hodinu.
- **Bez** 86Boxu, Qt, cage a ROM; menu nabízí jen DOSBox. Síť, Samba a FTP zůstávají.
- DOSBox má jako výchozí výstup SDL `texture` (OpenGL ES 2): výstup `opengl` se shadery
  potřebuje OpenGL 3.3, které GMA 3150 nemá.

### DOSBox 0.74-3 na framebufferu (Atom, bez Mesy)

```powershell
.\build.ps1 -Profile dosbox-atom-fb   # -> images\retro86-dosbox-atom-fb.img
```

Původní DOSBox 0.74-3 na SDL 1.2, jehož backend `fbcon` kreslí přímo do `/dev/fb0`
(framebuffer i915 KMS). Vůbec nemá Mesu, LLVM ani 3D ovladač, takže sestavení je krátké a na 3D jádru
GMA 3150 nezáleží.

- Framebuffer neumí přepínat režimy, proto DOSBox používá `output=overlay` s
  `fullresolution=desktop`: SDL obraz softwarově zvětší na celou obrazovku (zachová 4:3).
- Režim framebufferu určuje jádro: `video=1024x768` v `boot/grub/grub.cfg` na
  `RETRO_BOOT` (zbytek zvětší monitor). Menší režim znamená méně práce procesoru na snímek; odstraněním
  se použije nativní rozlišení.
- Nastavení DOSBoxu: `/data/home/.dosbox/dosbox-0.74-3.conf` (vytvoří se při prvním spuštění z
  `/etc/retro/dosbox-0.74-3.conf`, `cycles=max`). Vlastní `dosbox.conf` hry ho doplňuje.
- Proti Stagingu: bez emulace MT-32, starší emulace zvukových karet, ale méně náročný.

### Emulátory Macintosh a Sun (samostatný image)

```powershell
.\build.ps1 -Profile mac-sun    # -> images\retro86-mac-sun.img
```

Basilisk II (Mac 68k), SheepShaver (Mac PowerPC), Mini vMac (Macintosh Plus) a QEMU pro 32bitový
SPARC na stejném základu jako ostatní image (síť, Samba, FTP, SSH, `/data`, menu). Bez 86Boxu a
DOSBoxu. Sestaveno pro Core 2.

| Položka menu | Kam nahrát v `\\<IP>\data\` | Poznámky |
|---|---|---|
| Mini vMac | `mac\minivmac\vMac.ROM`, `disk1.dsk` ... | 512x342 zdvojnásobené na 1024x684 |
| Basilisk II | `mac\basilisk2\ROM`, disky a CD | JIT; nastavení v `prefs` |
| SheepShaver | `mac\sheepshaver\ROM`, disky a CD | JIT; nastavení v `prefs` |
| Sun SPARC | `sparc\<název>\*.iso` | SPARCstation 5 s TCX 1024x768; nastavení v `machine.conf` |

- **ROM a operační systémy nejsou součástí tohoto repozitáře.** Emulátory Maců se bez ROM
  nespustí. Nahrajte je po síti, nebo je vložte do image podle postupu níže.
- Sun: disk má SCSI ID 3 a CD má ID 6. S OpenBIOSem startují CD Solarisu 2.6, SunOS 4.1.4 a
  NetBSD/sparc; Solaris 2.2 ne.
- *Sun SPARC: create a machine* se zeptá na název a velikost disku (qcow2). QEMU nemá pro SPARC zvuk.
- **Ctrl+Alt+Backspace** požádá emulátor o ukončení, druhý stisk do 10 sekund ho ukončí.
- Myš: zrychluje ji patch SDL2, `MOUSE_SPEED` v `retro.conf` určuje, jak moc (1 = vypnuto).
- Obraz: SDL2 kreslí přímo do `/dev/fb0` (jeho ovladač `evdev` rozšířený v
  `external/patches-mac-sun/sdl2`). Tento adresář patchů používá jen tento image; DOSBox Staging v
  `retro86.img` má SDL2 beze změny.

### Všechno pro Core 2

```powershell
.\build.ps1 -Profile core2    # -> images\retro86-core2.img
```

Image pro 86Box a k tomu emulátory z image `mac-sun`, Hatari, SIMH a Hercules. Jádro, procesor
a Buildroot jsou stejné jako ve `full` a oba profily mají společný adresář sestavení. ROM a disky se nahrávají
přes Sambu nebo do `media/core2/` (viz níže).

| Emulátor | Počítače | Data |
|---|---|---|
| Hatari 2.6.1 | Atari ST, STE, TT, Falcon | `atari\`: disky `*.st`, `*.msa`; volitelný TOS `tos.img` (výchozí: volně šiřitelný EmuTOS), další v `tos\` k výběru přes F12; `hd\` = disk C:. F12 = nastavení |
| SIMH 3.12 | PDP-1/7/8/10/11, VAX, Nova, Eclipse, IBM 1401, Altair 8800 | `simh\<název>\<simulátor>.ini`, např. `pdp11.ini` |
| Hercules 3.13 | IBM System/370 a novější | `hercules\<název>\` se souborem `*.cnf` tam nebo v `conf\` (TK4-) |

- Hercules: panel operátora je na Ctrl+Alt+F3, terminál 3270 (`c3270`) se otevře na první konzoli.
  TK4- běží s Herculesem, který si přináší (`hercules/linux/64`), s naším jeho skripty nefungují.
- DOSBox zde kreslí přes SDL2 přímo do framebufferu. Přes KMS/DRM s OpenGL počítaným na
  procesoru, jako ve `full`, zůstane obrazovka OptiPlexu 330 černá. `VIDEO_OUT=drm` to vrátí zpět.

### ROM a disky uvnitř image

Všechno z `media/<profil>/` (např. `media/mac-sun/mac/basilisk2/ROM`) se vloží do image
jako obsah `/data`. Datový oddíl je pak ext4 bez ohledu na `DATA_FS` a první
start ho jen zvětší na celý disk. `media/` je v `.gitignore`; image se soubory, které nesmíte
šířit, nezveřejňujte.

## Zkouška v QEMU

```powershell
qemu-system-x86_64 -m 2G -cpu core2duo -drive file=images\retro86.img,format=raw -vga virtio -device intel-hda -device hda-duplex -nic user,hostfwd=tcp::2121-:21,hostfwd=tcp::4450-:445
```

## Začínáme

1. Podle potřeby upravte `retro.conf` na `RETRO_BOOT` (ve Windows se zobrazí jako disk). Hlavně `DATA_FS`
   a `PASSWORD`.
2. Spusťte OptiPlex z USB disku nebo SSD. Při prvním startu se vytvoří datový oddíl.
3. Sada ROM ([86Box/roms](https://github.com/86Box/roms) v6.0) je součástí image (`/usr/share/86Box/roms`).
   Další nebo novější ROM patří přes Sambu do `\\<IP>\data\86box\roms\`.
4. Stroj vytvořte a nastavte ve správci 86Boxu přímo na počítači, nebo nakopírujte stroj vytvořený ve Windows
   (adresář s `86box.cfg` a image disků) do `86box\vms\`.
5. Hry pro DOS patří do `dosbox\<název>\` (případně s `dosbox.conf`). Položka menu *DOSBox prompt* spustí
   DOSBox s celým adresářem `dosbox\` jako diskem C:.

`AUTOSTART` v `retro.conf`: prázdné = textové menu (výchozí), `86box` (správce), `86box:win98` (rovnou stroj), `dosbox` (příkazový řádek), `dosbox:doom` (hra).

### Rozlišení

`video=1024x768` v `boot/grub/grub.cfg` na `RETRO_BOOT` určuje režim menu, 86Boxu a DOSBoxu.
Další staré režimy 4:3: `800x600`, `640x480`. Bez `video=` se použije nativní režim monitoru.

### Grafika na OptiPlexu

86Box se zobrazuje přes framebuffer konzole (`VIDEO_OUT=fbdev` v `retro.conf`): cage skládá obraz v
paměti a změny kopíruje do `/dev/fb0` (`external/patches/cage/0002`). `VIDEO_OUT=drm`
používá přímo ovladač grafiky. Po každém běhu jsou logy v
`\\<IP>\data\log\` (`86box.log`, `graphics.log`).

**Rozsypaný text, bílá místo šedé** (GMA 3100, OptiPlex 330): hardware používá svou tabulku barev,
i když ji má i915 vypnutou, a v tabulce zůstává 16 barev textového režimu VGA a všechno ostatní
bílé. `retro-gamma` (`external/package/retro-gamma`) nahraje před spuštěním menu lineární tabulku;
v `log\gamma.log` je tabulka před a po.

Mesa 26 potřebuje pro ovladače Intel `i915` (GMA 3100) a `crocus` (GMA 4500) LLVM, proto pro ně image
nemá hardwarový ovladač GL (mnohem kratší sestavení, menší image). cage proto standardně běží s
`WLR_RENDERER=pixman` (softwarově), což pro okno 86Boxu stačí, protože 86Box
stejně kreslí emulovanou obrazovku na procesoru. Pro vyzkoušení hardwarového GL přidejte do defconfigu
`BR2_PACKAGE_MESA3D_LLVM=y` s ovladači gallium I915/CROCUS a vyprázdněte `WLR_RENDERER`.

### Výkon

Core 2 na 2,5–3 GHz zvládá v 86Boxu pohodlně stroje 286 až 486. Pentium 75–100 s Win95 je
zhruba strop. DOSBox Staging běží bez potíží.

## Aktualizace

Nový `rootfs.squashfs` zkopírujte do `RETRO_BOOT/boot/`. Starý přejmenujte na `rootfs.squashfs.old`:
menu GRUBu (`timeout=3` v `boot/grub/grub.cfg`) má položku, kterou se dá spustit.

## Uspořádání projektu

```
build.ps1, build.sh               sestavení v Dockeru
docker/Dockerfile                 sestavovací prostředí (Debian trixie)
scripts/br.sh                     obsluha Buildrootu uvnitř kontejneru
BUILDROOT_VERSION                 pevně daná verze Buildrootu
external/                         strom BR2_EXTERNAL
  configs/retro86_x86_64_defconfig
  package/86box/                  86Box (CMake, Qt6, Wayland)
  package/extra-cmake-modules/    KDE ECM (zachycení myši ve Waylandu pro 86Box)
  package/dosbox-staging/         DOSBox Staging (CMake)
  package/asio/                   samostatné Asio (jen hlavičky, pro DOSBox)
  package/basilisk2/, sheepshaver/, minivmac/, retro-sdl2-fbdev/   image Mac + Sun
  package/retro-gamma/            oprava tabulky barev pro Intel GMA
  board/retro86/
    linux.fragment                změny jádra proti x86_64_defconfig
    busybox.fragment              ftpd, tcpsvd, chpasswd
    initramfs/init                squashfs + overlay + switch_root
    post-build.sh, post-image.sh  práva, uživatel retro, initramfs, image
    genimage.cfg                  rozvržení disku
    grub-embed.cfg, grub.cfg      GRUB (vestavěná část + menu na RETRO_BOOT)
    retro.conf                    uživatelské nastavení
    rootfs-overlay/
      etc/init.d/S20data          první start: formátování; pak fsck + připojení /data
      etc/init.d/S30audio         zvuková karta, hlasitost
      etc/init.d/S40net           DHCP na pozadí
      etc/init.d/S41retro-auth    heslo z retro.conf
      etc/init.d/S50smb, S51ftp   Samba (ksmbd), FTP
      etc/init.d/S52ssh           SSH (Dropbear), klíč serveru v /data/ssh
      etc/ksmbd/ksmbd.conf        definice sdílené složky
      etc/retro/emulators.sh      položky menu pro emulátory Mac a Sun
      usr/bin/retro-launcher      autostart, menu, cage + 86Box, DOSBox
```

## Další úpravy

- **Grafická karta PCIe v OptiPlexu:** přidejte do defconfigu `NOUVEAU` (NVIDIA), nebo `R600`/`RADEONSI` + `MESA3D_LLVM`
  (AMD).
- **Kontrolní součty:** většina balíčků v `external/package` zatím nemá soubory `.hash`. Buildroot jen varuje.

## Licence

Copyright (C) 2026 valecko

Skripty, konfigurace a nástroje tohoto projektu jsou svobodný software: můžete je šířit
a upravovat podle podmínek GNU General Public License vydané Free Software
Foundation, a to buď verze 2, nebo (podle vašeho uvážení) kterékoli pozdější verze. Jsou poskytovány
bez jakékoli záruky. Viz [LICENSE](LICENSE). SPDX: `GPL-2.0-or-later`.

- **Patche** (`external/patches*`, `external/package/*/*.patch`) mají licenci softwaru,
  který mění.
- **Software v image** (Linux, 86Box, DOSBox a další) má vlastní licence. Cíl
  `legal-info` (`.\build.ps1 legal-info`) je shromáždí i se zdrojovými kódy.
- **ROM** nejsou součástí tohoto repozitáře a tato licence se na ně nevztahuje. Image `full`
  stahuje sadu ROM pro 86Box při sestavení; patří původním výrobcům, proto image,
  který ji obsahuje, dál nešiřte.
