#!/bin/bash
# Configure current Pale Moon with an isolated GCC targeting the Precise sysroot.
set -euo pipefail
if [ "$#" -ne 1 ] || [[ "$1" != amd64 && "$1" != i386 ]]; then
  echo "usage: $0 amd64|i386" >&2
  exit 2
fi
APP_DIR="$(cd "$(dirname "$0")/.." && pwd)"
ROOT_DIR="$(cd "$APP_DIR/../.." && pwd)"
PM_DIR="$APP_DIR/upstream/palemoon"
ARCH="$1"
SYSROOT="$ROOT_DIR/buildenv/precise/$ARCH"
CCACHE="$ROOT_DIR/tools/host/amd64/bin/ccache"
if [ ! -x "$CCACHE" ]; then
  CCACHE="$(command -v ccache || true)"
fi

if [ ! -x "$PM_DIR/mach" ] || [ ! -d "$PM_DIR/platform" ]; then
  echo "Clone Pale Moon into apps/navigator/upstream/palemoon and initialize its platform submodule first." >&2
  exit 1
fi
"$APP_DIR/scripts/apply-patches.sh"
"$APP_DIR/scripts/apply-branding.sh"
if [ "$ARCH" = amd64 ]; then
  target=x86_64-linux-gnu
  march=x86-64
  multiarch=x86_64-linux-gnu
  mozconfig="$APP_DIR/config/mozconfig"
else
  target=i686-linux-gnu
  march=i686
  multiarch=i386-linux-gnu
  mkdir -p "$APP_DIR/build"
  mozconfig="$APP_DIR/build/palemoon-i386.mozconfig"
  cat "$APP_DIR/config/mozconfig" > "$mozconfig"
  printf 'ac_add_options --target=i686-pc-linux\nac_add_options --host=i686-pc-linux\n' >> "$mozconfig"
fi

sudo python3 "$ROOT_DIR/scripts/normalize-sysroot-links.py" "$SYSROOT"
GCC_PREFIX="$ROOT_DIR/tools/toolchains/gcc-11.5.0-$ARCH"
if [ ! -x "$GCC_PREFIX/bin/$target-gcc" ] || [ ! -x "$GCC_PREFIX/bin/$target-g++" ]; then
  echo "Build the isolated GCC 11.5 $ARCH toolchain first (scripts/build-gcc-cross.sh $ARCH)." >&2
  exit 1
fi
if [ -x "$CCACHE" ]; then
  export CCACHE_DIR="$ROOT_DIR/buildenv/ccache/$ARCH"
  export CCACHE_COMPILERCHECK=content
  export CCACHE_MAXSIZE=10G
  CC_PREFIX="$CCACHE "
else
  CC_PREFIX=""
  echo "ccache is unavailable; configuring without the shared cache" >&2
fi
export CC="${CC_PREFIX}$GCC_PREFIX/bin/$target-gcc -march=$march -mtune=generic -msse2"
export CXX="${CC_PREFIX}$GCC_PREFIX/bin/$target-g++ -march=$march -mtune=generic -msse2"
export PKG_CONFIG_SYSROOT_DIR="$SYSROOT"
export PKG_CONFIG_LIBDIR="$SYSROOT/usr/lib/$multiarch/pkgconfig:$SYSROOT/usr/lib/pkgconfig:$SYSROOT/usr/share/pkgconfig"
export PATH="$ROOT_DIR/tools/host/amd64/bin:$PATH"
export MOZCONFIG="$mozconfig"
cd "$PM_DIR"
./mach configure
