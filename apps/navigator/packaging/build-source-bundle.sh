#!/usr/bin/env bash
# Run at release time against the exact browser checkout used for the DEB.
set -euo pipefail
app=$(cd "$(dirname "$0")/.." && pwd)
root=$(cd "$app/../.." && pwd)
version=35.1.0~kousaka5+jessie2
dir=${RELEASE_DIR:-$root/release/jessie}
pkg="$dir/kousaka-navigator_${version}_amd64.deb"
[[ $(dpkg-deb -f "$pkg" Version) == "$version" && $(dpkg-deb -f "$pkg" Architecture) == amd64 ]]
[[ $(dpkg-deb -f "$pkg" Package) == kousaka-navigator ]]
stage=$(mktemp -d)
trap 'rm -rf -- "$stage"' EXIT
out="$stage/source"
nav="$out/apps/navigator"
"$app/packaging/export-browser.sh" "$out"
mkdir -p "$out/scripts" "$out/tools/src"
cp -a "$app"/{branding,compliance,config,packaging,patches,scripts,tests,*.md} "$nav/"
cp -a "$root/scripts/"{build-gcc-cross.sh,normalize-sysroot-links.py,check-elf-compat.sh,normalize-deb-root.sh,deb-installed-size.sh,write-deb-changelog.sh} "$out/scripts/"
cp "$root/tools/src/"{gcc-11.5.0.sha512,gcc-11.5.0.tar.xz,yasm-1.3.0.tar.gz} "$out/tools/src/"
cp "$root/tools/src/gcc-11.5.0/"{gmp-6.1.0.tar.bz2,isl-0.18.tar.bz2,mpc-1.0.3.tar.gz,mpfr-3.1.6.tar.bz2} "$out/tools/src/"
(cd "$out/tools/src";grep 'gcc-11.5.0.tar.xz$' gcc-11.5.0.sha512 |sha512sum -c -
 sha512sum -c "$root/tools/src/gcc-11.5.0/contrib/prerequisites.sha512"
 echo '3dce6601b495f5b3d45b59f7d2492a340ee7e84b5beca17e48f862502bd5603f  yasm-1.3.0.tar.gz' |sha256sum -c -)
# Check the actual DEB against this fresh source export.
"$app/packaging/check-package.sh" "$pkg" "$nav/upstream/palemoon"
dpkg-query --admindir="$root/buildenv/jessie/amd64/var/lib/dpkg" -W -f='${binary:Package}\t${Version}\n' |
    LC_ALL=C sort >"$out/sysroot-packages.tsv"
cp "$app/SOURCE-BUILDING.md" "$out/README-SOURCE.md"
cp "$root/tools/src/gcc-11.5.0/"{COPYING3,COPYING.RUNTIME} "$out/tools/src/"
cat >"$out/SOURCE-MANIFEST.txt" <<END
Kousaka Navigator $version, Debian 8 Jessie amd64, GTK 2.24, glibc 2.19, SSE2
$(cat "$out/patches/upstream-pins")
Binary SHA-256: $(sha256sum "$pkg" | cut -d' ' -f1)
Browser compiler: GCC 11.5.0 targeting x86_64-linux-gnu
Assembler: Yasm 1.3.0
Build instructions: apps/navigator/SOURCE-BUILDING.md
Source inputs and modifications are already applied under apps/navigator/upstream/palemoon.
The supplemental Git patches alone omit the explicitly exported new files.
Independent derivative. See apps/navigator/COMPLIANCE-AUDIT.md for attribution.
END
(cd "$out";find . -type f ! -path ./FILES.sha256 -print0 | LC_ALL=C sort -z | xargs -0 sha256sum > FILES.sha256)
name="kousaka-navigator_${version/\~/.}_source.tar.xz"
tar --sort=name --mtime='UTC 2026-12-13' --owner=0 --group=0 --numeric-owner --format=gnu -cf - -C "$stage" source |
    xz -T4 -3 >"$stage/$name"
mv "$stage/$name" "$dir/$name"
(cd "$dir"; sha256sum "$name" > "$name.sha256")
