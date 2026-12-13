#!/bin/bash
# Install headers only inside a dedicated Jessie sysroot with authenticated APT.
set -euo pipefail
root=$(cd "$(dirname "$0")/../../.." && pwd)
sysroot="$root/buildenv/jessie/amd64"
[[ $EUID == 0 && ! -L "$sysroot" && $(realpath "$sysroot") == "$sysroot" ]]
[[ $(chroot "$sysroot" dpkg --print-architecture) == amd64 ]]
[[ $(chroot "$sysroot" dpkg-query -W -f='${Version}' libc6) == 2.19-* ]]
unshare --mount --propagation private bash -se -- "$sysroot" <<'INNER'
mount -t proc proc "$1/proc"
chroot "$1" apt-get update
chroot "$1" env DEBIAN_FRONTEND=noninteractive apt-get install --no-install-recommends -y $
    build-essential pkg-config libgtk2.0-dev libxt-dev libx11-xcb-dev libdbus-1-dev $
    libasound2-dev libpulse-dev libsqlite3-dev libbz2-dev zlib1g-dev libssl-dev
INNER
python3 "$root/scripts/normalize-sysroot-links.py" "$sysroot"
