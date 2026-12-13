#!/usr/bin/env bash
set -euo pipefail
app=$(cd "$(dirname "$0")/.." && pwd)
root=$(cd "$app/../.." && pwd)
if [[ ! -f "$app/build/palemoon-jessie/mach" ]];then PM_DIR="${PM_DIR:-$app/upstream/palemoon}";fi
pm="${PM_DIR:-$app/build/palemoon-jessie}"
sysroot="$root/buildenv/jessie/amd64"
gccroot="$root/tools/toolchains/gcc-11.5.0-amd64"
target=x86_64-linux-gnu
ccache="$root/tools/host/amd64/bin/ccache"
[[ -x "$ccache" ]] || ccache=$(command -v ccache || true)
obj="$pm/obj-jessie-x86_64"
mozconfig="$app/build/jessie-amd64.mozconfig"
[[ -f "$pm/mach" && -d "$pm/platform" ]] || { echo "Incomplete Jessie Navigator worktree: $pm" >&2; exit 1; }
[[ -x "$gccroot/bin/$target-gcc" && -x "$root/tools/host/amd64/bin/yasm" ]] || {
  echo "Missing Jessie cross compiler or Yasm" >&2; exit 1;
}
PM_DIR="$pm" "$app/scripts/apply-patches.sh"
PM_DIR="$pm" "$app/scripts/apply-branding.sh"
mkdir -p "$app/build"
mkdir -p "$root/logs" "$root/buildenv/ccache/jessie-amd64"
cp "$app/config/mozconfig" "$mozconfig"
printf 'mk_add_options MOZ_OBJDIR=%s\n' "$obj" >> "$mozconfig"
printf 'export CC="%s %s/bin/%s-gcc --sysroot=%s -march=x86-64 -mtune=generic -msse2"\n' \
  "$ccache" "$gccroot" "$target" "$sysroot" >> "$mozconfig"
printf 'export CXX="%s %s/bin/%s-g++ --sysroot=%s -march=x86-64 -mtune=generic -msse2"\n' \
  "$ccache" "$gccroot" "$target" "$sysroot" >> "$mozconfig"
export MOZCONFIG="$mozconfig"
export CCACHE_DIR="$root/buildenv/ccache/jessie-amd64" CCACHE_COMPILERCHECK=content CCACHE_MAXSIZE=10G
export CC="$ccache $gccroot/bin/$target-gcc --sysroot=$sysroot -march=x86-64 -mtune=generic -msse2"
export CXX="$ccache $gccroot/bin/$target-g++ --sysroot=$sysroot -march=x86-64 -mtune=generic -msse2"
export CPPFLAGS="-I$sysroot/usr/include/x86_64-linux-gnu ${CPPFLAGS:-}"
export CFLAGS="--sysroot=$sysroot -I$sysroot/usr/include/x86_64-linux-gnu ${CFLAGS:-}"
export CXXFLAGS="--sysroot=$sysroot -I$sysroot/usr/include/x86_64-linux-gnu ${CXXFLAGS:-}"
export PKG_CONFIG_SYSROOT_DIR="$sysroot"
export PKG_CONFIG_LIBDIR="$sysroot/usr/lib/x86_64-linux-gnu/pkgconfig:$sysroot/usr/lib/pkgconfig:$sysroot/usr/share/pkgconfig"
export PATH="$root/tools/host/amd64/bin:$PATH"
cd "$pm"
./mach configure > "$root/logs/navigator-jessie-configure.log" 2>&1 || {
  tail -n 100 "$root/logs/navigator-jessie-configure.log" >&2; exit 1;
}
./mach build "-j${JOBS:-6}" > "$root/logs/navigator-jessie-build.log" 2>&1 || {
  tail -n 100 "$root/logs/navigator-jessie-build.log" >&2; exit 1;
}
