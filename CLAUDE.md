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

## Language

- Answer the user in Czech.
- Everything in the repository is in English: code, comments, on-screen texts, docs, commit messages.
  The menu and other console texts are ASCII only.

## Folders

- Work in `D:\Sources\CPP\86box` (branch `main`) and `D:\Sources\CPP\86box-core2` (worktree, branch
  `core2`) without asking. `D:\Emulators\` is read-only. Ask before using any other folder.
- Temporary output (raw dumps, screenshots, unpacked archives) goes to the scratchpad, not to the
  project root.
- Prefer PowerShell for commands on Windows. The scripts in the image are POSIX sh (BusyBox).

## Several sessions at once

- Run `git status` before you start. Uncommitted changes you did not make belong to another session:
  do not commit, revert or reformat them. If they are in the part you need to change, stop and ask.
- Files that almost every session changes: `README.md`, `CLAUDE.md`, `TODO.md`, `TESTS.md`,
  `scripts/br.sh`, `build.ps1`, `external/Config.in`, and in `external/board/retro86/`: `retro.conf`,
  `linux.fragment`, `post-build.sh`, `post-image.sh`, `rootfs-overlay/`. Look at `git diff` of the
  file first, add or change only your own lines, and commit them at once, separately (no need to ask).
- `external/board/retro86/` is shared by the profiles: a change there needs a look at all of them.
- One build per profile at a time (same output directory in the `retro86-work` volume). Give the
  container a unique name, and never stop or remove containers, images or volumes of others.

## Commits

- Commit a larger finished piece of work (new emulator, new feature, refactoring) without asking, once
  it builds and passes its tests. Ask before committing other small changes.
- Add files one by one, never `git add -A`. Do not push unless asked.
- The repository is public: no IP addresses, passwords, keys or photos of the user's machines.

## Testing

- Test an image in QEMU inside Docker, without a window. Ask before starting anything that opens a
  window on the user's Windows desktop.
- Say what was tested in QEMU and what on the real machine. QEMU cannot show faults of the real
  graphics, sound or speed.
- Ask before writing a disk, restarting a machine or replacing the system on it. `/data` on the
  machines holds the user's files.
- Keep every script or tool whose result decided something in `tests/<area>/`, not only in the
  scratchpad, and describe it in `TESTS.md`: date, purpose, how to run it, result (OK, FAILED,
  PARTIAL, OBSOLETE), where it ran (QEMU or which machine) and whether to repeat it after changes.
- Before writing a new test, look in `TESTS.md` for a similar one. After a change, repeat the tests it
  affects.

## TODO.md

- Write down everything unfinished, untested, broken or proposed, with the date, so that another
  session can pick it up. Sections: New features, Bugs, Recommended, Optimization.
- When an item is done, remove it from there and record how it was verified in `TESTS.md`.

## Downloads

- Keep downloaded ROMs, disk images, documentation and source archives in `archive/<emulator>/` under
  `roms/`, `disks/`, `doc/`, `src/`. What Buildroot downloads by itself stays in its download cache.
- `archive/` is not in git. Write a `README.md` into each folder with the URL, size, SHA-256 and date
  of every file, so that it can be downloaded again and checked.

## Approach

- State your assumptions. When a request has several meanings or something is unclear, ask instead of
  choosing silently. If there is a simpler way, say so.
- Write the least code that solves the problem: no extra features, options or abstractions.
- Change only what the request needs. Do not improve or reformat code around it, keep its style, and
  mention unrelated dead code instead of deleting it. Clean up what your own change left unused.
- Set a checkable goal first (for a bug: reproduce it) and work until it is met.
