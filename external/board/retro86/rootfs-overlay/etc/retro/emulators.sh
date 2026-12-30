# Emulátory Macintosh a Sun pro retro-launcher (načítá se přes source). Každý
# se použije, jen když je jeho program v image (images\retro86-mac-sun.img).

MAC=/data/mac
SPARC=/data/sparc

# Spustí program SDL2 přímo na framebufferu konzole, bez
# kompozitoru (ovladač SDL "evdev" + SDL_FBDEV, patches-mac-sun/sdl2).
# Log: \\<IP>\data\log\<název>.log
on_fb() {
    name=$1; shift
    # MOUSE_SPEED v retro.conf: 1 až 10, 1 = bez zrychlení
    case "$MOUSE_SPEED" in
        [1-9]|[1-9].[0-9]|10) speed=$MOUSE_SPEED ;;
        *) speed=3 ;;
    esac
    clear
    (
        export SDL_VIDEODRIVER=evdev SDL_FBDEV=/dev/fb0
        export SDL_EVDEV_MOUSE_SPEED=$speed
        export SDL_RENDER_DRIVER=software SDL_VIDEO_MINIMIZE_ON_FOCUS_LOSS=0
        exec "$@"
    ) >"$LOG" 2>&1
    rc=$?
    kbd_mode -u 2>/dev/null     # pro případ, že byl program násilně ukončen
    mkdir -p /data/log
    tail -c 100000 "$LOG" >"/data/log/$name.log"
    # 143 = ukončeno přes Ctrl+Alt+Backspace
    if { [ $rc -ne 0 ] && [ $rc -ne 143 ]; } || grep -q '^ERROR' "$LOG"; then
        # varování o zvuku na pomalém PC by zakryla příčinu
        grep -v '^ALSA lib' "$LOG" | tail -n 12 >"$RETRO_RUN/error"
        dialog --title " $name ended with an error " --textbox "$RETRO_RUN/error" 18 76
    fi
    return $rc
}

# První soubor v adresáři $1 odpovídající některému z dalších argumentů (na velikosti písmen nezáleží)
first_file() {
    dir=$1; shift
    for pat in "$@"; do
        f=$(find "$dir" -maxdepth 1 -type f -iname "$pat" 2>/dev/null | sort | head -n 1)
        [ -n "$f" ] && { echo "$f"; return 0; }
    done
    return 1
}

need_rom() {
    dialog --msgbox "$1 needs a ROM image from a Macintosh.\n\nCopy it over the network as\n$2" 10 66
}

# Basilisk II a SheepShaver mají společný formát nastavení i volby.
#   run_macemu NÁZEV PROGRAM ADRESÁŘ
run_macemu() {
    title=$1 prog=$2 id=$3 dir=$MAC/$3
    mkdir -p "$dir" "$MAC/share"
    # Výchozí nastavení, zkopíruje se jednou; uživatelova kopie pak zůstává
    [ -f "$dir/prefs" ] || cp "/etc/retro/$3.prefs" "$dir/prefs"
    rom=$(first_file "$dir" 'ROM' '*.rom' '*rom*') || {
        need_rom "$title" "$dir/ROM"; return 1; }
    set -- --config "$dir/prefs" --rom "$rom"
    # Image disků v adresáři, pokud nastavení neuvádí vlastní
    if ! grep -qE '^(disk|cdrom) ' "$dir/prefs"; then
        if ! first_file "$dir" '*.dsk' '*.img' '*.hfv' '*.hda' '*.image' >/dev/null; then
            dialog --yesno "There is no disk image in\n$dir\n\nCreate an empty 500 MB disk (hd.hfv)?" 9 60 \
                && truncate -s 500M "$dir/hd.hfv"
        fi
        for f in "$dir"/*; do
            case "$f" in
                *.[dD][sS][kK]|*.[iI][mM][gG]|*.[hH][fF][vV]|*.[hH][dD][aA]|*.[iI][mM][aA][gG][eE])
                    set -- "$@" --disk "$f" ;;
                *.[iI][sS][oO]|*.[tT][oO][aA][sS][tT]|*.[cC][dD][rR])
                    set -- "$@" --cdrom "$f" ;;
            esac
        done
    fi
    on_fb "$id" "$prog" "$@"
}

# Macintosh Plus: vMac.ROM, disky disk1.dsk, disk2.dsk ... se vloží při startu
run_minivmac() {
    dir=$MAC/minivmac
    mkdir -p "$dir"
    rom=$(first_file "$dir" 'vMac.ROM' '*.rom' 'ROM') || {
        need_rom "Mini vMac" "$dir/vMac.ROM (Macintosh Plus, 128 KB)"; return 1; }
    on_fb minivmac minivmac -r "$rom" -d "$dir"
}

# Stroj SPARC: /data/sparc/<název>/ s disk.qcow2 (nebo *.img), případně
# s image CD *.iso a nastavením v machine.conf
run_sparc() {
    dir=$SPARC/$1
    [ -d "$dir" ] || { dialog --msgbox "Machine '$1' not found in $SPARC" 6 60; return 1; }
    MACHINE=SS-5 MEM=128 VIDEO=tcx ARGS=
    if [ -f "$dir/machine.conf" ]; then
        tr -d '\r' <"$dir/machine.conf" | grep -E '^(MACHINE|MEM|VIDEO|ARGS)=[^`$;|&<>()]*$' \
            | sed -n "s/^\([A-Z]*\)=\"\{0,1\}\([^\"']*\)\"\{0,1\}\$/\1='\2'/p" >"$RETRO_RUN/machine.conf"
        . "$RETRO_RUN/machine.conf"
    fi
    # Disk = SCSI ID 3, CD = ID 6 s bloky 512 bajtů, jako ve skutečném Sunu:
    # instalátor SunOS 4 je najde jen tam
    boot=c
    set -- -M "$MACHINE" -m "$MEM" -vga "$VIDEO" -g 1024x768x8 -nic user \
           -display sdl -full-screen
    if disk=$(first_file "$dir" '*.qcow2'); then
        set -- "$@" -drive "file=$disk,format=qcow2,if=scsi,bus=0,unit=3"
    elif disk=$(first_file "$dir" '*.img'); then
        set -- "$@" -drive "file=$disk,format=raw,if=scsi,bus=0,unit=3"
    fi
    if iso=$(first_file "$dir" '*.iso'); then
        set -- "$@" -drive "file=$iso,format=raw,if=none,id=cd,readonly=on" \
            -device scsi-cd,drive=cd,scsi-id=6,physical_block_size=512,logical_block_size=512
        dialog --defaultno --yesno "Boot from the CD image?\n${iso##*/}" 8 60 && boot=d
    fi
    # shellcheck disable=SC2086
    on_fb sparc qemu-system-sparc "$@" -boot "$boot" $ARGS
}

# Zeptá se na název a velikost disku a vytvoří adresář stroje
new_sparc() {
    dialog --inputbox "Name of the new SPARC machine\n(letters, digits, - and _):" 10 50 2>"$RETRO_RUN/name" || return 0
    name=$(cat "$RETRO_RUN/name")
    case "$name" in ''|-*|*[!A-Za-z0-9_-]*) dialog --msgbox "Not a valid name." 6 40; return 1 ;; esac
    [ -e "$SPARC/$name" ] && { dialog --msgbox "'$name' already exists." 6 40; return 1; }
    dialog --inputbox "Disk size in MB\n(SunOS 4 and old Solaris: at most 2000):" 10 50 2000 2>"$RETRO_RUN/size" || return 0
    size=$(cat "$RETRO_RUN/size")
    case "$size" in ''|*[!0-9]*) dialog --msgbox "Not a valid size." 6 40; return 1 ;; esac
    mkdir -p "$SPARC/$name"
    qemu-img create -q -f qcow2 "$SPARC/$name/disk.qcow2" "${size}M" >"$LOG" 2>&1 || {
        dialog --textbox "$LOG" 0 0; return 1; }
    sed "s/@NAME@/$name/" /etc/retro/sparc-machine.conf >"$SPARC/$name/machine.conf"
    dialog --msgbox "Created $SPARC/$name\n\nCopy an installation CD image (*.iso) into it over the network and start the machine from the menu." 10 66
}
