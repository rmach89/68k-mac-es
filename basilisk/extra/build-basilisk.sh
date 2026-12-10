#!/bin/bash
# Rebuilds extra/BasiliskII (x86_64, SDL2, JIT) from source. Run on Ubuntu 24.04
# or another distro with glibc 2.38 to 2.39 so the binary runs on Batocera 40+.
# Needs: build-essential autoconf automake libsdl2-dev git
#
# The included binary was built from kanjitalk755/macemu commit
# cd4d15058182c4835ecc1fbfb14fccd749ef2ae3 (Basilisk II 1.1, GPL-2.0, see COPYING),
# with BIN/CUE support and batocera.patch (SIGUSR1 clean shutdown; exit when
# BASILISK_EXIT_APP quits; automatic Mac OS install; game-mode splash).
set -e
COMMIT="${1:-cd4d15058182c4835ecc1fbfb14fccd749ef2ae3}"
OUT="$(cd "$(dirname "$0")" && pwd)/BasiliskII"
WORK="$(mktemp -d)"
git clone https://github.com/kanjitalk755/macemu "${WORK}/macemu"
cd "${WORK}/macemu"
git checkout "${COMMIT}"
git apply "$(dirname "${OUT}")/batocera.patch"
cd BasiliskII/src/Unix
NO_CONFIGURE=1 ./autogen.sh
./configure --enable-sdl-video --enable-sdl-audio --without-gtk --without-mon --disable-vosf --without-esd \
    --with-bincue --enable-jit-compiler --disable-xf86-dga --disable-xf86-vidmode --disable-fbdev-dga
make -j"$(nproc)"
strip -o "${OUT}" BasiliskII
echo "Built ${OUT}"
