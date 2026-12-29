# Minicomputers, mainframes and the Atari for retro-launcher (sourced). Each
# one is used only when its program is in the image.

SIMH=/data/simh
SIMH_BIN=/usr/lib/simh
HERC=/data/hercules
ATARI=/data/atari

# --- SIMH: text only, on this console ---------------------------------------

# Machine = /data/simh/<name>/ with <simulator>.ini, e.g. pdp11.ini
simh_ini() {
    for f in "$1"/*.ini; do
        s=${f##*/}; s=${s%.ini}
        [ -x "$SIMH_BIN/$s" ] && { echo "$s"; return 0; }
    done
    return 1
}

simh_console() {
    clear
    echo "Ctrl+E = back to the simulator prompt (sim>), there: exit"
    echo
    (cd "$1" && "$SIMH_BIN/$2")
    rc=$?
    stty sane
    return $rc
}

run_simh() {
    sim=$(simh_ini "$SIMH/$1") || {
        dialog --msgbox "$SIMH/$1 has no <simulator>.ini\n\nThe name selects the simulator, e.g. pdp11.ini or vax.ini." 9 64
        return 1; }
    simh_console "$SIMH/$1" "$sim"
}

simh_name() {
    case "$1" in
        pdp1)     echo "DEC PDP-1" ;;
        pdp7)     echo "DEC PDP-7" ;;
        pdp8)     echo "DEC PDP-8" ;;
        pdp10)    echo "DEC PDP-10 (KS10)" ;;
        pdp11)    echo "DEC PDP-11 (SMEP SM 4-20, SM 52/11)" ;;
        vax)      echo "DEC MicroVAX 3900" ;;
        vax780)   echo "DEC VAX-11/780" ;;
        nova)     echo "Data General Nova" ;;
        eclipse)  echo "Data General Eclipse" ;;
        hp2100)   echo "HP 2100 / 21MX" ;;
        ibm1130)  echo "IBM 1130" ;;
        i1401)    echo "IBM 1401" ;;
        s3)       echo "IBM System/3" ;;
        altair)   echo "Altair 8800" ;;
        altairz80) echo "Altair 8800 with Z80 (CP/M)" ;;
        *)        echo "$1" ;;
    esac
}

# A simulator without a prepared machine: just its prompt, in /data/simh
simh_prompt() {
    set --
    for f in "$SIMH_BIN"/*; do
        s=${f##*/}
        set -- "$@" "$s" "$(simh_name "$s")"
    done
    dialog --menu "Simulator (starts at its sim> prompt in $SIMH):" 0 64 0 "$@" \
        2>"$RETRO_RUN/sim" || return 0
    simh_console "$SIMH" "$(cat "$RETRO_RUN/sim")"
}

# --- Hercules: panel on console 3, 3270 terminal here -------------------------

# System = /data/hercules/<name>/ with a configuration file *.cnf (also in
# conf/, as in TK4-). Paths in it are relative to the system's directory.
run_hercules() {
    dir=$HERC/$1
    if ! pidof hercules >/dev/null; then
        cnf=$(first_file "$dir" 'hercules.cnf' '*.cnf' '*.conf') \
            || cnf=$(first_file "$dir/conf" '*.cnf' '*.conf') || {
            dialog --msgbox "$dir has no configuration file (*.cnf)." 7 64
            return 1; }
        # shellcheck disable=SC2016
        openvt -c 3 -- /bin/sh -c \
            'cd "$1" && TERM=linux hercules -f "$2" 2>"$3"' sh "$dir" "$cnf" "$LOG"
        echo "$1" >"$RETRO_RUN/hercules"
        sleep 2
        pidof hercules >/dev/null || {
            dialog --msgbox "Hercules did not start. See the menu item Last emulator log." 7 64
            return 1; }
    elif [ "$1" != "$(cat "$RETRO_RUN/hercules")" ]; then
        dialog --msgbox "Hercules is already running '$(cat "$RETRO_RUN/hercules")'." 7 60
        return 1
    fi
    dialog --msgbox "Operator panel: Ctrl+Alt+F3, back here: Ctrl+Alt+F1\n\nThe 3270 terminal opens now. Leave it with Ctrl+] and quit.\nMore terminals: tn3270 to $(ip_address), port 3270." 10 66
    clear
    c3270 localhost:3270
    stty sane
    if pidof hercules >/dev/null && dialog --defaultno --yesno \
        "Stop Hercules?\n\nShut the operating system in it down first. With No it keeps running and the menu item opens the terminal again." 10 64
    then
        killall hercules
        i=0
        while pidof hercules >/dev/null && [ $i -lt 10 ]; do sleep 1; i=$((i + 1)); done
    fi
    return 0
}

# --- Hatari: Atari ST/STE/TT/Falcon --------------------------------------------

# F12 = settings (machine, disks, TOS). Saved ones are used from then on.
run_hatari() {
    mkdir -p "$ATARI/hd"
    set -- --configfile "$ATARI/hatari.cfg" --fullscreen --confirm-quit off
    if [ ! -f "$ATARI/hatari.cfg" ]; then
        tos=$(first_file "$ATARI" 'tos.img' '*.rom' 'tos*.img') \
            || tos=/usr/share/hatari/tos.img
        set -- "$@" --tos "$tos" --machine ste --memsize 4 --harddrive "$ATARI/hd"
        if floppy=$(first_file "$ATARI" '*.st' '*.msa' '*.stx' '*.dim'); then
            set -- "$@" --disk-a "$floppy"
        fi
    fi
    on_fb hatari hatari "$@"
}
