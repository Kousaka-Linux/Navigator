#!/bin/bash
# Isolated GCC rebuild using the exact archived compiler sources.
set -euo pipefail
root=$(cd "$(dirname "$0")/../../.." && pwd)
sysroot="$root/buildenv/jessie/amd64"
test -f "$sysroot/usr/include/stdio.h"
cd "$root/tools/src"
grep 'gcc-11.5.0.tar.xz$' gcc-11.5.0.sha512 | sha512sum -c -
if [[ ! -d gcc-11.5.0 ]];then tar -xf gcc-11.5.0.tar.xz;fi
cd gcc-11.5.0
for name in gmp-6.1.0.tar.bz2 isl-0.18.tar.bz2 mpc-1.0.3.tar.gz mpfr-3.1.6.tar.bz2;do
    [[ -f $name ]] || cp "../$name" .
done
sha512sum -c contrib/prerequisites.sha512
./contrib/download_prerequisites
mkdir -p "$root/tools/build/gcc-11.5.0-amd64"
cd "$root/tools/build/gcc-11.5.0-amd64"
"$root/tools/src/gcc-11.5.0/configure" \
    --build=x86_64-linux-gnu --host=x86_64-linux-gnu --target=x86_64-linux-gnu \
    --prefix="$root/tools/toolchains/gcc-11.5.0-amd64" --with-sysroot="$sysroot" \
    --with-native-system-header-dir=/usr/include --enable-languages=c,c++ \
    --enable-threads=posix --enable-shared --enable-multiarch --disable-bootstrap \
    --disable-multilib --disable-nls --disable-libsanitizer --disable-libquadmath \
    --disable-libgomp --disable-libssp --disable-libstdcxx-pch --with-system-zlib
make -j"${JOBS:-6}"
make install
