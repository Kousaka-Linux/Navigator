#!/bin/bash
# Build GCC 11.5 as an isolated cross-toolchain whose C++ runtime targets Precise.
set -euo pipefail
if [ "$#" -ne 1 ] || [[ "$1" != amd64 && "$1" != i386 ]]; then
  echo "usage: $0 amd64|i386" >&2
  exit 2
fi
ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
ARCH="$1"
VERSION=11.5.0
TRIPLET=x86_64-linux-gnu
if [ "$ARCH" = amd64 ]; then
  TARGET=x86_64-linux-gnu
else
  TARGET=i686-linux-gnu
fi
SYSROOT="$ROOT_DIR/buildenv/precise/$ARCH"
SOURCE_DIR="$ROOT_DIR/tools/src/gcc-$VERSION"
BUILD_DIR="$ROOT_DIR/tools/build/gcc-$VERSION-$ARCH"
PREFIX="$ROOT_DIR/tools/toolchains/gcc-$VERSION-$ARCH"
ARCHIVE="$ROOT_DIR/tools/src/gcc-$VERSION.tar.xz"
LOG_DIR="$ROOT_DIR/logs"
LOG_FILE="$LOG_DIR/gcc-$VERSION-$ARCH.log"
mkdir -p "$ROOT_DIR/tools/src" "$ROOT_DIR/tools/build" "$LOG_DIR"

# GCC sub-configures cache host/target settings. Reconfigure only after clearing
# the build tree whenever this recipe or the Precise package set changes.
CONFIG_HASH="$(sha256sum "$0" "$SYSROOT/var/lib/dpkg/status" | sha256sum | cut -d' ' -f1)"
STAMP="$BUILD_DIR/.kousaka-config.sha256"
if [ ! -f "$STAMP" ] || [ "$(cat "$STAMP")" != "$CONFIG_HASH" ]; then
  rm -rf "$BUILD_DIR"
  mkdir -p "$BUILD_DIR"
  printf '%s\n' "$CONFIG_HASH" > "$STAMP"
fi

if [ ! -f "$ARCHIVE" ]; then
  curl --fail --location --proto '=https' --tlsv1.2 \
    "https://gcc.gnu.org/pub/gcc/releases/gcc-$VERSION/gcc-$VERSION.tar.xz" \
    --output "$ARCHIVE"
fi
curl --fail --location --proto '=https' --tlsv1.2 \
  "https://gcc.gnu.org/pub/gcc/releases/gcc-$VERSION/sha512.sum" \
  --output "$ROOT_DIR/tools/src/gcc-$VERSION.sha512"
cd "$ROOT_DIR/tools/src"
grep "gcc-$VERSION.tar.xz$" "gcc-$VERSION.sha512" | sha512sum --check --status

if [ ! -d "$SOURCE_DIR" ]; then
  tar -xf "$ARCHIVE"
  sed -i 's#http://gcc.gnu.org/pub/gcc/infrastructure/#https://gcc.gnu.org/pub/gcc/infrastructure/#' \
    "$SOURCE_DIR/contrib/download_prerequisites"
  (cd "$SOURCE_DIR" && ./contrib/download_prerequisites)
else
  sed -i 's#http://gcc.gnu.org/pub/gcc/infrastructure/#https://gcc.gnu.org/pub/gcc/infrastructure/#' \
    "$SOURCE_DIR/contrib/download_prerequisites"
fi
cd "$BUILD_DIR"
"$SOURCE_DIR/configure" \
  --build=x86_64-linux-gnu --host=x86_64-linux-gnu --target="$TARGET" \
  --prefix="$PREFIX" --with-sysroot="$SYSROOT" \
  --with-native-system-header-dir=/usr/include \
  --enable-languages=c,c++ --enable-threads=posix --enable-shared \
  --enable-multiarch \
  --disable-bootstrap --disable-multilib --disable-nls \
  --disable-libsanitizer --disable-libquadmath --disable-libgomp \
  --disable-libssp --disable-libstdcxx-pch \
  --with-system-zlib
if ! make -j6 > "$LOG_FILE" 2>&1; then
  tail -n 100 "$LOG_FILE" >&2
  exit 1
fi
if ! make install >> "$LOG_FILE" 2>&1; then
  tail -n 100 "$LOG_FILE" >&2
  exit 1
fi
"$PREFIX/bin/$TARGET-gcc" --version | head -1
"$PREFIX/bin/$TARGET-g++" -print-sysroot
