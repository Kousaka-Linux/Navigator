#!/bin/bash
# Configure and compile the pinned Pale Moon source for a Precise sysroot.
set -euo pipefail
if [ "$#" -ne 1 ] || [[ "$1" != amd64 && "$1" != i386 ]]; then
  echo "usage: $0 amd64|i386" >&2
  exit 2
fi
APP_DIR="$(cd "$(dirname "$0")/.." && pwd)"
ROOT_DIR="$(cd "$APP_DIR/../.." && pwd)"
ARCH="$1"
SYSROOT="$ROOT_DIR/buildenv/precise/$ARCH"
GCC_PREFIX="$ROOT_DIR/tools/toolchains/gcc-11.5.0-$ARCH"
if [ "$ARCH" = amd64 ]; then
  TARGET=x86_64-linux-gnu
  MARCH=x86-64
  MULTIARCH=x86_64-linux-gnu
  MOZCONFIG="$APP_DIR/config/mozconfig"
else
  TARGET=i686-linux-gnu
  MARCH=i686
  MULTIARCH=i386-linux-gnu
  MOZCONFIG="$APP_DIR/build/palemoon-i386.mozconfig"
fi
if [ ! -x "$GCC_PREFIX/bin/$TARGET-gcc" ] || [ ! -x "$ROOT_DIR/tools/host/amd64/bin/yasm" ]; then
  echo "Build the GCC 11.5 $ARCH toolchain and staged Yasm first." >&2
  exit 1
fi
PM_DIR="$APP_DIR/upstream/palemoon"
"$APP_DIR/scripts/apply-branding.sh"
if [ "$ARCH" = amd64 ]; then
  OBJDIR="$PM_DIR/obj-x86_64-pc-linux-gnu"
else
  OBJDIR="$PM_DIR/obj-i686-pc-linux"
fi
CONFIG_HASH="$( {
  printf '%s\n' "$APP_DIR" "$PM_DIR" "$SYSROOT" "$GCC_PREFIX" "$TARGET" "$MARCH" "$MOZCONFIG"
  sha256sum \
  "$APP_DIR/config/mozconfig" \
  "$APP_DIR/scripts/build.sh" \
  "$APP_DIR/scripts/apply-branding.sh" \
  "$PM_DIR/palemoon/confvars.sh" \
  "$APP_DIR/scripts/configure.sh" \
  "$SYSROOT/var/lib/dpkg/status"
  "$GCC_PREFIX/bin/$TARGET-gcc" --version | head -1
  "$ROOT_DIR/tools/host/amd64/bin/yasm" --version | head -1
} | sha256sum | cut -d' ' -f1)"
CONFIG_STAMP="$OBJDIR/.kousaka-config.sha256"
if [ ! -f "$OBJDIR/config.status" ] || [ ! -f "$CONFIG_STAMP" ] || \
   [ "$(cat "$CONFIG_STAMP")" != "$CONFIG_HASH" ] || \
   [ "${RECONFIGURE:-0}" = 1 ]; then
  if [ -d "$OBJDIR" ]; then
    python3 - "$OBJDIR" <<'PY'
from pathlib import Path
import shutil, sys
shutil.rmtree(Path(sys.argv[1]))
PY
  fi
  "$APP_DIR/scripts/configure.sh" "$ARCH"
  printf '%s\n' "$CONFIG_HASH" > "$CONFIG_STAMP"
fi
export MOZCONFIG
CCACHE="$ROOT_DIR/tools/host/amd64/bin/ccache"
if [ ! -x "$CCACHE" ]; then
  CCACHE="$(command -v ccache || true)"
fi
if [ -x "$CCACHE" ]; then
  export CCACHE_DIR="$ROOT_DIR/buildenv/ccache/$ARCH"
  export CCACHE_COMPILERCHECK=content
  export CCACHE_MAXSIZE=10G
  CC_PREFIX="$CCACHE "
else
  CC_PREFIX=""
  echo "ccache is unavailable; compiling without the shared cache" >&2
fi
export CC="${CC_PREFIX}$GCC_PREFIX/bin/$TARGET-gcc -march=$MARCH -mtune=generic -msse2"
export CXX="${CC_PREFIX}$GCC_PREFIX/bin/$TARGET-g++ -march=$MARCH -mtune=generic -msse2"
export PKG_CONFIG_SYSROOT_DIR="$SYSROOT"
export PKG_CONFIG_LIBDIR="$SYSROOT/usr/lib/$MULTIARCH/pkgconfig:$SYSROOT/usr/lib/pkgconfig:$SYSROOT/usr/share/pkgconfig"
export PATH="$ROOT_DIR/tools/host/amd64/bin:$PATH"
JOBS="${JOBS:-6}"
cd "$PM_DIR"
exec ./mach build "-j$JOBS"
