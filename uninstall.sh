#!/bin/bash
# 68k Mac Uninstall (Basilisk II). Removes the emulator, its service and the
# links it made, and the two 68k Macintosh systems. Keeps your Mac OS ROM
# (/userdata/bios/basilisk), games (/userdata/roms/mac68k*), saves and
# Mac OS disk (/userdata/saves/mac68k) and the MobyGames settings.

ADDON_DIR="/userdata/system/add-ons/basilisk"
SERVICE="/userdata/system/services/basilisk"
ES_DIR="/userdata/system/configs/emulationstation"
CONF="/userdata/system/batocera.conf"

if [ -t 0 ] && [ -z "${BASILISK_YES:-}" ]; then
    printf "Remove 68k Mac (Basilisk II)? Your games and saves are kept. [y/N] "
    read -r answer
    case "${answer}" in y|Y|yes|YES) ;; *) echo "Nothing removed."; exit 0 ;; esac
fi

echo "Removing 68k Mac (Basilisk II)..."
pkill -f "${ADDON_DIR}/BasiliskII" >/dev/null 2>&1

# Stopping the service removes its links and restores anything it backed up
batocera-services stop basilisk >/dev/null 2>&1
batocera-services disable basilisk >/dev/null 2>&1
[ -x "${SERVICE}" ] && "${SERVICE}" stop >/dev/null 2>&1
rm -f "${SERVICE}"

rm -rf "${ADDON_DIR:?}"
rm -f "${ES_DIR}/es_systems_mac68k.cfg" "${ES_DIR}/es_features_mac68k.cfg"
rm -f /userdata/system/logs/basilisk*.log

if [ -f "${CONF}" ]; then
    sed -i -E '/^(mac68k|mac68kinstall)\.(emulator|core)=basilisk$/d; /^(mac68k|mac68kinstall)\.bezel=none$/d' "${CONF}"
fi

echo "68k Mac has been removed. Your ROM, Mac OS disk, games and saves were kept."
killall -9 emulationstation 2>/dev/null
