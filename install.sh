#!/bin/bash
# 68k Mac for Batocera: Basilisk II (68040 Macs, System 7.5.3 - Mac OS 8.1)
# with two EmulationStation systems, 68k Macintosh (games) and 68k Macintosh
# Install (drop games in to add them). Batocera 40+ on x86_64.
#
#   curl -L https://github.com/rmach89/68k-mac-es/raw/main/install.sh | bash
#
# Options (environment):
#   BASILISK_OS=<path or link>   your own Mac OS install CD (or floppy) image
#   BASILISK_ROM=<path or link>  your own 68k Mac ROM file (Quadra 650 best)
#   BASILISK_MOBY_KEY=<key>      your MobyGames API key, for the scraper
#   BASILISK_SRC=<folder>        install from a local copy of the repo
#   BASILISK_NO_AUTOSETUP=1      don't start installing Mac OS right away
#
# Installs to /userdata/system/add-ons/basilisk and a service
# (/userdata/system/services/basilisk) that links it into the system at
# every boot. No batocera-save-overlay.

APP_NAME="68k Mac (Basilisk II)"
REPO="rmach89/68k-mac-es"
REPO_URL="${BASILISK_BASE_URL:-}"
ADDON_DIR="/userdata/system/add-ons/basilisk"
SERVICE="/userdata/system/services/basilisk"
ES_DIR="/userdata/system/configs/emulationstation"
ROM_DIR="/userdata/roms/mac68k"
INSTALL_DIR="/userdata/roms/mac68kinstall"
BIOS_DIR="/userdata/bios/basilisk"
SAVES_DIR="/userdata/saves/mac68k"
MOBY_CONF="/userdata/system/configs/basilisk/mobygames.conf"
SRC="${BASILISK_SRC:-}"
WORK_DIR="/userdata/system/.basilisk-install-tmp"
STEP=0
STEPS=34

fail() {
    echo "ERROR: $1"
    rm -rf "${WORK_DIR}"
    command -v dialog >/dev/null 2>&1 && [ -r /dev/tty ] && dialog --title "${APP_NAME}" --msgbox "$1" 10 64 < /dev/tty 2>/dev/null
    exit 1
}

# fetch <path in the repo> <destination> [big]: with a running count, and a
# progress bar for big files
fetch() {
    mkdir -p "$(dirname "$2")"
    STEP=$((STEP + 1))
    printf '  [%2d/%d] %s\n' "${STEP}" "${STEPS}" "$1"
    if [ -n "${SRC}" ]; then
        cp -f "${SRC}/$1" "$2" || fail "Missing $1 in ${SRC}."
    elif [ "${3:-}" = "big" ]; then
        wget -q --show-progress --progress=bar:force -O "$2" "${REPO_URL}/$1" 2>&1 || fail "Failed to download $1."
    else
        wget -q -O "$2" "${REPO_URL}/$1" || fail "Failed to download $1."
    fi
}

# Download from the newest commit itself: those addresses never change, so
# GitHub's cache cannot hand out an older copy right after an update.
pick_repo_url() {
    [ -n "${REPO_URL}" ] && return
    local sha
    sha="$(wget -q -O - "https://api.github.com/repos/${REPO}/commits/main" 2>/dev/null | grep -m1 '"sha"' | cut -d'"' -f4)"
    # The API allows 60 requests an hour; git's own ref list has no such limit
    [ -n "${sha}" ] || sha="$(wget -q -O - "https://github.com/${REPO}.git/info/refs?service=git-upload-pack" 2>/dev/null \
        | tr -d '\0' | grep -a -o '[0-9a-f]\{40\} refs/heads/main' | head -n1 | cut -c1-40)"
    if [ -n "${sha}" ]; then
        REPO_URL="https://raw.githubusercontent.com/${REPO}/${sha}"
        echo "Version: ${sha:0:7}"
    else
        REPO_URL="https://raw.githubusercontent.com/${REPO}/main"
        echo "Version: latest (GitHub may still hand out an older copy for a few minutes)"
    fi
}

main() {
    [ "$(uname -m)" = "x86_64" ] || fail "${APP_NAME} needs an x86_64 PC (this is $(uname -m))."
    echo "Batocera $(batocera-version 2>/dev/null || echo '(unknown version)')"

    if [ -x "${SERVICE}" ]; then
        batocera-services stop basilisk >/dev/null 2>&1 || "${SERVICE}" stop >/dev/null 2>&1
    fi

    pick_repo_url
    echo "Downloading Basilisk II..."
    rm -rf "${WORK_DIR}"
    mkdir -p "${WORK_DIR}"
    fetch basilisk/extra/BasiliskII "${WORK_DIR}/BasiliskII" big
    chmod +x "${WORK_DIR}/BasiliskII"
    # Only missing libraries are a problem here (Basilisk II may print its help and
    # then stop with an unrelated message, which is fine).
    check="$(SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy HOME="${WORK_DIR}" "${WORK_DIR}/BasiliskII" --help 2>&1 | head -n 5)"
    if echo "${check}" | grep -qiE "error while loading shared libraries|GLIBC_[0-9.]+' not found|cannot execute"; then
        fail "Basilisk II cannot run on this Batocera (40 or newer is needed): ${check}"
    fi

    echo "Installing to ${ADDON_DIR}..."
    old_conf_backup=""
    mkdir -p "${ADDON_DIR}"
    mv -f "${WORK_DIR}/BasiliskII" "${ADDON_DIR}/BasiliskII"
    rm -rf "${WORK_DIR}"
    rm -rf "${ADDON_DIR}/rootfs" "${ADDON_DIR}/art"

    for f in launcher setup quit scrape cleanup macimage.py macos-meta.py mobygames.py launchbox.py artsources.py box3d.py blank-macos-hfs-2g.bin.gz COPYING; do
        fetch "basilisk/extra/${f}" "${ADDON_DIR}/${f}"
    done
    fetch uninstall.sh "${ADDON_DIR}/uninstall.sh"
    chmod +x "${ADDON_DIR}/launcher" "${ADDON_DIR}/setup" "${ADDON_DIR}/quit" "${ADDON_DIR}/scrape" "${ADDON_DIR}/cleanup" "${ADDON_DIR}/uninstall.sh"
    for f in logo-mac68k.png logo-mac68kinstall.png background-mac68k.jpg icon-mac68k.png icon-basilisk.png icon-uninstall.png macos-box3d.png; do
        fetch "basilisk/extra/art/${f}" "${ADDON_DIR}/art/${f}"
    done

    # Files the service links into the system at every boot
    for sys in mac68k mac68kinstall; do
        fetch basilisk/extra/mac68k.keys "${ADDON_DIR}/rootfs/usr/share/evmapy/${sys}.keys"
    done
    for f in BasiliskII Mac68k-Scraper Mac68k-Uninstall; do
        fetch "basilisk/extra/desktop/${f}.desktop" "${ADDON_DIR}/rootfs/usr/share/applications/${f}.desktop"
    done

    # Emulator code for Batocera 40-43 (configgen) and 44+ (batocera-launch)
    fetch basilisk/generator/basilisk/__init__.py "${ADDON_DIR}/generator/basilisk/__init__.py"
    fetch basilisk/generator/basilisk/basiliskGenerator.py "${ADDON_DIR}/generator/basilisk/basiliskGenerator.py"
    fetch basilisk/launch/batocera_launch_basilisk/__init__.py "${ADDON_DIR}/launch/batocera_launch_basilisk/__init__.py"
    dist_info="${ADDON_DIR}/launch/batocera_launch_basilisk-1.0.dist-info"
    mkdir -p "${dist_info}"
    printf 'Metadata-Version: 2.1\nName: batocera-launch-basilisk\nVersion: 1.0\n' > "${dist_info}/METADATA"
    printf '[batocera_launch.emulators]\nbasilisk = batocera_launch_basilisk:BasiliskII\n' > "${dist_info}/entry_points.txt"

    echo "Adding the 68k Macintosh systems to EmulationStation..."
    fetch basilisk/extra/es_systems_mac68k.cfg "${ES_DIR}/es_systems_mac68k.cfg"
    fetch basilisk/extra/es_features_mac68k.cfg "${ES_DIR}/es_features_mac68k.cfg"

    # Folders, with a guide in each ROM folder (ROM folders may be links to other drives)
    for d in "${ROM_DIR}" "${INSTALL_DIR}"; do [ -L "${d}" ] || mkdir -p "${d}"; done
    mkdir -p "${BIOS_DIR}" "${SAVES_DIR}/shared" "${SAVES_DIR}/games"
    fetch basilisk/extra/info-mac68k.txt "${ROM_DIR}/info.txt"
    fetch basilisk/extra/info-mac68kinstall.txt "${INSTALL_DIR}/info.txt"
    if [ ! -e "${ROM_DIR}/Mac OS.68k" ]; then
        printf '# Boots Mac OS to the desktop.\n' > "${ROM_DIR}/Mac OS.68k"
    fi
    # Its box art (the Mac OS 8.1 box) and description, developer, date... in
    # the game list (empty fields only, so art you set yourself is kept)
    mkdir -p "${ROM_DIR}/images"
    # (an older copy this add-on shipped is replaced; art you put there yourself is kept)
    box="${ROM_DIR}/images/Mac OS-box3d.png"
    if [ ! -e "${box}" ] || case "$(md5sum < "${box}" | cut -d' ' -f1)" in bf7e2b56875a98540f53817f889769d9|895a2fc7f37abd4e368e42d94711ea63) true ;; *) false ;; esac; then
        cp -f "${ADDON_DIR}/art/macos-box3d.png" "${box}"
    fi
    python3 "${ADDON_DIR}/macos-meta.py" || echo "WARNING: could not add the Mac OS details to the game list."
    cat > "${BIOS_DIR}/info.txt" <<'EOF'
68k Mac (Basilisk II) needs two things of your own here:

1. A 68k Mac ROM file, any name. Best: Quadra 650 / 610 / 800 (1 MB).
   Also fine: Quadra 700 / 900 / 950, Centris, LC 475, IIci (512 KB).
   Not usable: Mac Plus, SE, Classic, Mac II/IIx/SE30 (not 32-bit clean),
   and PowerPC "Mac OS ROM" files (those are for SheepShaver).

2. A Mac OS install image: System 7.5.3, 7.6.1, Mac OS 8.0 or 8.1
   (a CD image: .iso .toast .cdr .img .dmg, or a full set of install floppy
   images: .image .img .dsk - put all the disks of the set here).

Then open F1 > Applications > 68k Mac. It creates a formatted 2 GB hard disk
(/userdata/saves/mac68k/System.dsk, "Macintosh HD"), starts up from your
install media and runs the installer by itself. Pick Macintosh HD if asked.
Mac OS shuts down back to ES when the installer quits. Remove the install
images from here afterwards.

Already have a Basilisk II Mac OS disk? Put it at
/userdata/saves/mac68k/System.dsk.
EOF
    rm -f "${BIOS_DIR}/_put_files_here.txt"

    # MobyGames scraper settings (your own key)
    mkdir -p "$(dirname "${MOBY_CONF}")"
    if [ ! -f "${MOBY_CONF}" ]; then
        printf '# MobyGames scraper for 68k Macintosh\n# Your API key: mobygames.com > your profile > API\napi_key=\n# Game image in ES: box3d, front or screenshot\nimage=box3d\n# Seconds between API requests (free keys allow 360 an hour: 10)\ndelay=10\n' > "${MOBY_CONF}"
    fi
    [ -n "${BASILISK_MOBY_KEY:-}" ] && sed -i "s|^api_key=.*|api_key=${BASILISK_MOBY_KEY}|" "${MOBY_CONF}"

    echo "Installing the basilisk service..."
    fetch basilisk/extra/basilisk-service "${SERVICE}"
    chmod +x "${SERVICE}"
    batocera-services enable basilisk >/dev/null 2>&1
    batocera-services start basilisk || "${SERVICE}" start

    # The user's own 68k Mac ROM (copied or downloaded into the bios folder)
    rom_src="${BASILISK_ROM:-}"
    have_rom() { [ -n "$(python3 "${ADDON_DIR}/macimage.py" find-rom "${BIOS_DIR}" 2>/dev/null)" ]; }
    if [ -z "${rom_src}" ] && ! have_rom && command -v dialog >/dev/null 2>&1 && [ -r /dev/tty ]; then
        rom_src="$(dialog --title "${APP_NAME}: Mac ROM" --timeout 300 --inputbox \
            "68k Mac needs a ROM file from your own 68k Mac. A Quadra 650 ROM (1 MB) works best; Quadra 610/800/700/900 or IIci ROMs work too.\n\nEnter its path on this machine or a link to your copy.\n\nLeave blank to skip: you can put it in ${BIOS_DIR} later (any name)." \
            16 70 3>&1 1>&2 2>&3 < /dev/tty)"
        clear
    fi
    if [ -n "${rom_src}" ]; then
        case "${rom_src}" in
            http://*|https://*|ftp://*) wget -q -O "${BIOS_DIR}/mac68k.rom" "${rom_src}" || echo "WARNING: could not download the ROM." ;;
            *) cp -f "${rom_src}" "${BIOS_DIR}/" 2>/dev/null || echo "WARNING: could not copy ${rom_src}." ;;
        esac
        have_rom || echo "WARNING: that file is not a usable 68k Mac ROM (see ${BIOS_DIR}/info.txt)."
    fi

    # Mac OS: the user's own install CD image (asked for when there is a terminal)
    os_image="${BASILISK_OS:-}"
    have_os_image() { [ -n "$(find "${BIOS_DIR}" -maxdepth 1 \( -type f -o -type l \) \( -iname '*.iso' -o -iname '*.toast' -o -iname '*.cdr' -o -iname '*.dmg' -o -iname '*.img' -o -iname '*.image' -o -iname '*.dsk' \) ! -iname System.dsk 2>/dev/null | head -n1)" ]; }
    if [ -z "${os_image}" ] && [ ! -f "${SAVES_DIR}/System.dsk" ] && ! have_os_image \
            && command -v dialog >/dev/null 2>&1 && [ -r /dev/tty ]; then
        os_image="$(dialog --title "${APP_NAME}: Mac OS" --timeout 300 --inputbox \
            "68k Mac needs your own Mac OS install CD image: System 7.5.3, 7.6.1, Mac OS 8.0 or 8.1.\n\nEnter its path on this machine (e.g. /userdata/MacOS81.iso) or a link to your copy (.iso .toast .cdr .img .dmg).\n\nLeave blank to skip: you can put it in ${BIOS_DIR} later." \
            16 70 3>&1 1>&2 2>&3 < /dev/tty)"
        clear
    fi

    echo
    echo "${APP_NAME} is installed."
    if { [ -n "${os_image}" ] || have_os_image; } && have_rom; then
        if "${ADDON_DIR}/setup" ${os_image:+"${os_image}"}; then
            # Mac OS not installed yet: start installing it straight away, through
            # ES once it is back up (the same as picking Mac OS Desktop)
            if ! python3 "${ADDON_DIR}/macimage.py" has-system "${SAVES_DIR}/System.dsk" >/dev/null 2>&1 \
                    && [ -z "${BASILISK_NO_AUTOSETUP:-}" ]; then
                echo
                echo "Mac OS will now install by itself on the TV (5-15 minutes) and return to"
                echo "EmulationStation when done. Leave the controller alone meanwhile."
                setsid bash -c '
                    for i in $(seq 1 90); do
                        sleep 2
                        curl -s -m 2 http://127.0.0.1:1234/runningGame >/dev/null 2>&1 && break
                    done
                    sleep 8
                    curl -s -m 5 http://127.0.0.1:1234/reloadgames >/dev/null 2>&1
                    sleep 6
                    curl -s -m 5 -X POST -d "$1" http://127.0.0.1:1234/launch >/dev/null 2>&1
                ' _ "${ROM_DIR}/Mac OS.68k" </dev/null >/dev/null 2>&1 &
            fi
        else
            echo "Mac OS setup did not finish; see above. Run ${ADDON_DIR}/setup again any time."
        fi
    elif [ ! -f "${SAVES_DIR}/System.dsk" ]; then
        echo "Next: put your 68k Mac ROM and your Mac OS install image (System 7.5.3 to"
        echo "Mac OS 8.1) in ${BIOS_DIR} and open F1 > Applications > 68k Mac."
        echo "See ${BIOS_DIR}/info.txt."
    fi
    echo "Then drop games into ${INSTALL_DIR} (see info.txt there)."
    killall -9 emulationstation 2>/dev/null
    exit 0
}

# The whole script is read before anything runs (safe with "curl ... | bash")
main "$@" < /dev/null
