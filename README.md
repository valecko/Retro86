# Retro86

A minimal bootable image for **86Box** and **DOSBox Staging**, in the style of Batocera.
Target hardware: **Dell OptiPlex 330 / 360 / 780** (Core 2, Intel GMA 3100/4500, BIOS).
Write it to a USB stick or SSD, boot it, and the 86Box VM manager comes up.

- **Buildroot 2026.02.3 (LTS)**: BusyBox init, eudev, Linux 6.19, Mesa (i915/crocus), ALSA
- **86Box v6.0 with the full Qt6 GUI** (VM manager, all settings) in the **cage** kiosk compositor (Wayland)
- **DOSBox Staging v0.83.1** (SDL2 directly on KMS/DRM), MT-32 and FluidSynth
- **Network**: DHCP, **Samba** `\\<IP>\data` (in-kernel ksmbd), **FTP** (busybox ftpd), **SSH** (Dropbear)
- No X server, systemd, LLVM, or desktop

## Disk layout

| Part | Contents | Mounted |
|---|---|---|
| MBR + 1 MiB | GRUB for BIOS | – |
| p1 FAT32 `RETRO_BOOT` (768 MB) | `boot/bzImage`, `boot/initrd.gz`, **`boot/rootfs.squashfs`**, `retro.conf`, GRUB, `EFI/` | `/boot` **read-only** |
| p2 `RETRO_DATA` | `86box/roms`, `86box/vms/<name>`, `dosbox/<name>`, `config`, `home` | `/data` |

As in Batocera, `RETRO_DATA` is **formatted on first boot** across the rest of the disk. The filesystem
is chosen in `retro.conf` **before the first boot** with `DATA_FS`:

| `DATA_FS` | Pros | Cons |
|---|---|---|
| **`ext4`** (default) | most robust against power cuts (`data=journal` + fsck on boot) | Windows cannot read it (use Samba/FTP) |
| `btrfs` | snapshots, checksums, consistent after a power cut | VM disk images fragment (copy-on-write), slower on a Core 2 |
| `exfat` | readable directly in Windows | no journal: a power cut can damage files being written |

To change it later: delete partition 2 (e.g. with `wipefs -a`). On the next boot it is formatted again.

### Why it survives being switched off

1. The initramfs mounts `rootfs.squashfs` read-only and puts a **tmpfs overlay** on top. Changes to the
   system exist only in RAM. **Nothing is ever written to RETRO_BOOT.**
2. Only `/data` is written to (ext4 `data=journal`, `e2fsck -p` on every boot).
3. The filesystem *inside* an emulated disk (FAT in DOS/Win9x) can still get damaged on power loss,
   just like on a real PC. Protection: VHD differencing disks in 86Box, or backups over Samba.

## Network

- DHCP runs in the background, so a missing cable does not delay boot. The IP address is shown in the menu.
- **Samba:** `\\<IP>\data`, user **retro**, password from `retro.conf` (`PASSWORD`, default `retro`).
  Windows 10/11 blocks guest access, so it needs a user account.
- **FTP:** `ftp://<IP>`, same user, root of the server = `/data`.
- **SSH:** `ssh root@<IP>` (or `retro`), same password, or public keys in `\\<IP>\data\ssh\authorized_keys`.
  The host key is in the same directory, so it survives a restart. Copy files with `scp -O`.
- Console: **Ctrl+Alt+F2**, user `root` or `retro`, same password.
- Everything can be turned off in `retro.conf` (`NETWORK=off`, `SMB=no`, `FTP=no`, `SSH=no`).
  FTP sends the password in plain text: fine on a home LAN only.

## Build (Windows + Docker Desktop)

```powershell
.\build.ps1
```

The first build takes roughly 1.5–2.5 hours (toolchain, Qt6, Mesa, kernel; LLVM is not needed).
Later builds take minutes thanks to ccache. The result is `images\retro86.img`. Write it with
balenaEtcher or Rufus (DD mode).

Buildroot, the build output, the download cache, and ccache all live in the Docker volume `retro86-work`.

```powershell
.\build.ps1 menuconfig          # choose packages
.\build.ps1 savedefconfig       # save the choice back to external/configs/
.\build.ps1 linux-menuconfig    # kernel (permanent changes go in board/retro86/linux.fragment)
.\build.ps1 86box-dirclean      # rebuild one package from scratch
.\build.ps1 shell               # shell inside the container (/work/output)
```

### DOSBox-only image for Atom (Zotac ZBOX SD-ID12)

```powershell
.\build.ps1 -Profile dosbox-atom    # -> images\retro86-dosbox-atom.img
```

Defconfig `external/configs/retro86_dosbox_atom_defconfig`, built into its own output directory
(`/work/output-dosbox-atom`), so it does not disturb the 86Box image. The other commands take
`-Profile` too (`.\build.ps1 -Profile dosbox-atom menuconfig`).

- **CPU:** `bonnell` (Atom D525 and other first-generation Atoms: SSSE3, no SSE4), 64-bit.
- **Graphics:** Mesa with LLVM, so the hardware `i915` driver for the GMA 3150 is there, plus
  `llvmpipe` as the software fallback (`GL_DRIVER=software` in `retro.conf`). LLVM makes the first
  build about an hour longer.
- **No** 86Box, Qt, cage or ROMs; the menu offers DOSBox only. Network, Samba and FTP stay.
- DOSBox defaults to the SDL `texture` output (OpenGL ES 2): the `opengl` output with shaders
  needs OpenGL 3.3, which GMA 3150 does not have.

### DOSBox 0.74-3 on the framebuffer (Atom, no Mesa)

```powershell
.\build.ps1 -Profile dosbox-atom-fb   # -> images\retro86-dosbox-atom-fb.img
```

The original DOSBox 0.74-3 on SDL 1.2, whose `fbcon` backend draws straight into `/dev/fb0`
(i915 KMS framebuffer). No Mesa, LLVM or 3D driver at all, so the build is short and the GMA 3150
3D core does not matter.

- The framebuffer cannot switch modes, so DOSBox uses `output=overlay` with
  `fullresolution=desktop`: SDL scales the picture in software to the whole screen (4:3 kept).
- The framebuffer mode comes from the kernel: `video=1024x768` in `boot/grub/grub.cfg` on
  `RETRO_BOOT` (the monitor scales it up). A smaller mode means less CPU work per frame; remove it
  for the native resolution.
- DOSBox settings: `/data/home/.dosbox/dosbox-0.74-3.conf` (created on first start from
  `/etc/retro/dosbox-0.74-3.conf`, `cycles=max`). A game's own `dosbox.conf` is layered on top.
- Compared to Staging: no MT-32 emulation, older sound card emulation, but lighter.

### Macintosh and Sun emulators (separate image)

```powershell
.\build.ps1 -Profile mac-sun    # -> images\retro86-mac-sun.img
```

Basilisk II (68k Mac), SheepShaver (PowerPC Mac), Mini vMac (Macintosh Plus) and QEMU for 32-bit
SPARC, on the same base as the other images (network, Samba, FTP, SSH, `/data`, menu). No 86Box or
DOSBox. Built for Core 2.

| Menu item | Put on `\\<IP>\data\` | Notes |
|---|---|---|
| Mini vMac | `mac\minivmac\vMac.ROM`, `disk1.dsk` ... | 512x342 doubled to 1024x684 |
| Basilisk II | `mac\basilisk2\ROM`, disks and CDs | JIT; settings in `prefs` |
| SheepShaver | `mac\sheepshaver\ROM`, disks and CDs | JIT; settings in `prefs` |
| Sun SPARC | `sparc\<name>\*.iso` | SPARCstation 5 with a 1024x768 TCX; settings in `machine.conf` |

- **ROMs and operating systems are not part of this repository.** The Mac emulators do not start
  without a ROM. Copy them over the network, or put them into the image as described below.
- Sun: the disk has SCSI ID 3 and the CD ID 6. With OpenBIOS the CDs of Solaris 2.6, SunOS 4.1.4 and
  NetBSD/sparc boot; Solaris 2.2 does not.
- *Sun SPARC: create a machine* asks for a name and a disk size (qcow2). QEMU has no sound for SPARC.
- **Ctrl+Alt+Backspace** asks the emulator to quit, a second press within 10 seconds ends it.
- Mouse: accelerated by the SDL2 patch, `MOUSE_SPEED` in `retro.conf` sets how much (1 = off).
- Picture: SDL2 draws straight into `/dev/fb0` (its `evdev` driver, extended by
  `external/patches-mac-sun/sdl2`). Only this image uses that patch directory; DOSBox Staging in
  `retro86.img` keeps the unmodified SDL2.

### Everything for Core 2

```powershell
.\build.ps1 -Profile core2    # -> images\retro86-core2.img
```

The 86Box image plus the emulators of the `mac-sun` image, Hatari, SIMH and Hercules. Kernel, CPU
and Buildroot are the same as in `full`, and both profiles share one build directory. ROMs and disks go over
Samba or into `media/core2/` (see below).

| Emulator | Computers | Data |
|---|---|---|
| Hatari 2.6.1 | Atari ST, STE, TT, Falcon | `atari\`: disks `*.st`, `*.msa`; optional TOS `tos.img` (default: the free EmuTOS), others in `tos\` to choose with F12; `hd\` = drive C:. F12 = settings |
| SIMH 3.12 | PDP-1/7/8/10/11, VAX, Nova, Eclipse, IBM 1401, Altair 8800 | `simh\<name>\<simulator>.ini`, e.g. `pdp11.ini` |
| Hercules 3.13 | IBM System/370 and later | `hercules\<name>\` with `*.cnf` there or in `conf\` (TK4-) |

- Hercules: the operator panel is on Ctrl+Alt+F3, a 3270 terminal (`c3270`) opens on the first console.
  TK4- runs with the Hercules it brings along (`hercules/linux/64`), its scripts do not work with ours.
- DOSBox draws through SDL2 straight into the framebuffer here. Over KMS/DRM with OpenGL computed by the
  CPU, as in `full`, the screen stays black on the OptiPlex 330. `VIDEO_OUT=drm` switches back.

### ROMs and disks inside the image

Everything in `media/<profile>/` (for example `media/mac-sun/mac/basilisk2/ROM`) is built into the
image as the contents of `/data`. The data partition is then ext4 regardless of `DATA_FS`, and the
first boot only grows it to the whole disk. `media/` is in `.gitignore`; do not publish images built
with files you may not distribute.

## Test in QEMU

```powershell
qemu-system-x86_64 -m 2G -cpu core2duo -drive file=images\retro86.img,format=raw -vga virtio -device intel-hda -device hda-duplex -nic user,hostfwd=tcp::2121-:21,hostfwd=tcp::4450-:445
```

## Getting started

1. Edit `retro.conf` on `RETRO_BOOT` if needed (it shows up in Windows as a disk). Mainly `DATA_FS`
   and `PASSWORD`.
2. Boot the OptiPlex from the stick or disk. On first boot the data partition is created.
3. The ROM set ([86Box/roms](https://github.com/86Box/roms) v6.0) is part of the image (`/usr/share/86Box/roms`).
   Extra or newer ROMs go over Samba to `\\<IP>\data\86box\roms\`.
4. Create and configure a VM in the 86Box manager on the machine itself, or copy in a VM made on Windows
   (a directory with `86box.cfg` and disk images) to `86box\vms\`.
5. DOS games go to `dosbox\<name>\` (optionally with `dosbox.conf`). The menu item *DOSBox prompt* starts
   DOSBox with the whole `dosbox\` directory as drive C:.

`AUTOSTART` in `retro.conf`: empty = text menu (default), `86box` (manager), `86box:win98` (VM directly), `dosbox` (prompt), `dosbox:doom` (game).

### Resolution

`video=1024x768` in `boot/grub/grub.cfg` on `RETRO_BOOT` sets the mode of the menu, 86Box and DOSBox.
Other old 4:3 modes: `800x600`, `640x480`. Without `video=` the monitor's native mode is used.

### Graphics on the OptiPlex

86Box is shown through the console framebuffer (`VIDEO_OUT=fbdev` in `retro.conf`): cage composites in
memory and copies the changes to `/dev/fb0` (`external/patches/cage/0002`). `VIDEO_OUT=drm`
uses the graphics driver directly. After each run the logs are in
`\\<IP>\data\log\` (`86box.log`, `graphics.log`).

**Garbled text, white instead of grey** (GMA 3100, OptiPlex 330): the hardware applies its colour table
even though i915 has it switched off, and the table still holds the 16 VGA text colours with everything
else white. `retro-gamma` (`external/package/retro-gamma`) loads a linear table before the menu starts;
`log\gamma.log` has the table before and after.

Mesa 26 needs LLVM for the Intel `i915` (GMA 3100) and `crocus` (GMA 4500) drivers, so the image
ships no hardware GL driver for them (much shorter build, smaller image). cage therefore runs with
`WLR_RENDERER=pixman` (software) by default, which is enough for the 86Box window because 86Box
renders the emulated screen on the CPU anyway. To try hardware GL, add `BR2_PACKAGE_MESA3D_LLVM=y`
together with the I915/CROCUS gallium drivers to the defconfig and clear `WLR_RENDERER`.

### Performance

A Core 2 at 2.5–3 GHz runs 286 to 486 machines comfortably in 86Box. A Pentium 75–100 with Win95 is
about the ceiling. DOSBox Staging runs without trouble.

## Updating

Copy a new `rootfs.squashfs` to `RETRO_BOOT/boot/`. Rename the old one to `rootfs.squashfs.old`:
the GRUB menu (`timeout=3` in `boot/grub/grub.cfg`) has an entry to boot it.

## Project layout

```
build.ps1, build.sh               build in Docker
docker/Dockerfile                 build environment (Debian trixie)
scripts/br.sh                     wrapper around Buildroot inside the container
BUILDROOT_VERSION                 pinned Buildroot version
external/                         BR2_EXTERNAL tree
  configs/retro86_x86_64_defconfig
  package/86box/                  86Box (CMake, Qt6, Wayland)
  package/extra-cmake-modules/    KDE ECM (Wayland mouse capture in 86Box)
  package/dosbox-staging/         DOSBox Staging (Meson, wraps downloaded by Buildroot)
  package/asio/                   standalone Asio (header only, for DOSBox)
  package/basilisk2/, sheepshaver/, minivmac/, retro-sdl2-fbdev/   Mac + Sun image
  package/retro-gamma/            colour table fix for the Intel GMA
  board/retro86/
    linux.fragment                kernel changes on top of x86_64_defconfig
    busybox.fragment              ftpd, tcpsvd, chpasswd
    initramfs/init                squashfs + overlay + switch_root
    post-build.sh, post-image.sh  permissions, user retro, initramfs, image
    genimage.cfg                  disk layout
    grub-embed.cfg, grub.cfg      GRUB (built-in part + menu on RETRO_BOOT)
    retro.conf                    user configuration
    rootfs-overlay/
      etc/init.d/S20data          first boot: format; then fsck + mount /data
      etc/init.d/S30audio         sound card, volume
      etc/init.d/S40net           DHCP in the background
      etc/init.d/S41retro-auth    password from retro.conf
      etc/init.d/S50smb, S51ftp   Samba (ksmbd), FTP
      etc/init.d/S52ssh           SSH (Dropbear), host key in /data/ssh
      etc/ksmbd/ksmbd.conf        share definition
      etc/retro/emulators.sh      menu actions of the Mac and Sun emulators
      usr/bin/retro-launcher      autostart, menu, cage + 86Box, DOSBox
```

## Tuning

- **A PCIe graphics card in the OptiPlex:** add `NOUVEAU` (NVIDIA), or `R600`/`RADEONSI` + `MESA3D_LLVM`
  (AMD) to the defconfig.
- **Checksums:** packages in `external/package` do not have `.hash` files yet. Buildroot only warns.

## License

Copyright (C) 2026 valecko

The scripts, configuration and tools of this project are free software: you can redistribute them
and/or modify them under the terms of the GNU General Public License as published by the Free Software
Foundation, either version 2 of the License, or (at your option) any later version. They come without
any warranty. See [LICENSE](LICENSE). SPDX: `GPL-2.0-or-later`.

- **Patches** (`external/patches*`, `external/package/*/*.patch`) are under the license of the software
  they change.
- **The software in the images** (Linux, 86Box, DOSBox and so on) keeps its own licenses. The
  `legal-info` target (`.\build.ps1 legal-info`) collects them together with the sources.
- **ROMs** are not part of this repository and are not covered by this license. The `full` image
  downloads the 86Box ROM set during the build; it belongs to the original manufacturers, so do not
  redistribute an image that contains it.
