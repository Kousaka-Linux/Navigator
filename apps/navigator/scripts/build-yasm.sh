#!/bin/bash
# Build Yasm 1.3.0 as an isolated x86 host assembler for the Pale Moon build.
set -euo pipefail
APP_DIR="$(cd "$(dirname "$0")/.." && pwd)"
ROOT_DIR="$(cd "$APP_DIR/../.." && pwd)"
VERSION=1.3.0
ARCHIVE="$ROOT_DIR/tools/src/yasm-$VERSION.tar.gz"
SOURCE_DIR="$ROOT_DIR/tools/src/yasm-$VERSION"
BUILD_DIR="$ROOT_DIR/tools/build/yasm-$VERSION"
PREFIX="$ROOT_DIR/tools/host/amd64"
SHA256=3dce6601b495f5b3d45b59f7d2492a340ee7e84b5beca17e48f862502bd5603f
mkdir -p "$ROOT_DIR/tools/src" "$ROOT_DIR/tools/build"
if [ ! -f "$ARCHIVE" ]; then
  curl --fail --location --proto '=https' --tlsv1.2 \
    "https://www.tortall.net/projects/yasm/releases/yasm-$VERSION.tar.gz" \
    --output "$ARCHIVE"
fi
echo "$SHA256  $ARCHIVE" | sha256sum --check --status
if [ ! -d "$SOURCE_DIR" ]; then
  tar -xzf "$ARCHIVE" -C "$ROOT_DIR/tools/src"
fi
mkdir -p "$BUILD_DIR"
cd "$BUILD_DIR"
CFLAGS="${CFLAGS:--O2} -std=gnu17" \
  "$SOURCE_DIR/configure" --prefix="$PREFIX" --bindir="$PREFIX/bin"
make -j6
make install
install -m 0644 "$SOURCE_DIR/COPYING" "$PREFIX/yasm-$VERSION.COPYING"
"$PREFIX/bin/yasm" --version
