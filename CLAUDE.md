# Notes for Claude

## Builds for the owner always contain all ROMs and the needed disk images

- Every image built for the owner of this project must work right after writing it to a disk: it
  contains **all ROMs** and **all necessary system disks / CD images** for the emulators in that
  profile. Do not hand over an image with "copy the ROM yourself" steps if the file is available.
- The files belong in `media/<profile>/` (profile name as in `scripts/br.sh`, e.g. `media/mac-sun/`).
  Its contents become `/data` in the image, so use the same layout as on the data partition
  (`mac/basilisk2/ROM`, `sparc/<name>/...`). See `external/board/retro86/post-image.sh`.
- A profile with `media/` needs `BR2_PACKAGE_E2FSPROGS_RESIZE2FS=y` and
  `BR2_PACKAGE_HOST_E2FSPROGS=y` in its defconfig.
- Source of ROMs and disks: `D:\Emulators\`. Copy from there, never move or change the originals.
- `mac-sun`: Mini vMac = System 7.5.5 + 7.0.1; Basilisk II = Quadra 605 ROM + a 500 MB disk made from
  the Mini vMac one (without the "General Controls" panel and "Backdrop", which stop it on a Quadra);
  SheepShaver = installed Mac OS 9.0.4; Sun = Solaris 2.6, SunOS 4.1.4 (`D:\Emulators\Sun\`), NetBSD.
- When something is missing, say exactly which file, and ask before downloading it.
- The 86Box ROM set is already part of the `full` profile (`external/package/86box-roms`).

## Never publish them

- ROMs, system disks and images that contain them are copyrighted and for the owner's own use only.
  `media/`, `images/` and `*.rom` are in `.gitignore`: never commit, push, or attach them to a
  release. The repository has a GitHub remote.
- A build without `media/<profile>/` gives an image without them; that is the variant for others.
