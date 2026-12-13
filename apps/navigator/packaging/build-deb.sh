#!/usr/bin/env bash
set -euo pipefail

APP_DIR="$(cd "$(dirname "$0")/.." && pwd)"
ROOT_DIR="$(cd "$APP_DIR/../.." && pwd)"
SOURCE_DATE_EPOCH=${SOURCE_DATE_EPOCH:-$(git -C "$ROOT_DIR" log -1 --format=%ct 2>/dev/null || echo 0)}
export SOURCE_DATE_EPOCH
ARCH="${1:-amd64}"
DISTRO="${2:-jessie}"
if [[ $DISTRO = jessie && -f $APP_DIR/build/palemoon-jessie/mach ]]; then
  PM_DIR="${PM_DIR:-$APP_DIR/build/palemoon-jessie}"
else
  PM_DIR="${PM_DIR:-$APP_DIR/upstream/palemoon}"
fi
MOZCONFIG="${MOZCONFIG:-}"
if [[ "$ARCH" != amd64 ]]; then
  echo "Only the completed amd64 build is packageable currently (requested: $ARCH)." >&2
  exit 2
fi

case "$DISTRO" in
  precise)
    BUILD_DIR="$PM_DIR/obj-x86_64-pc-linux-gnu"
    PRIVATE_RUNTIME="$ROOT_DIR/artifacts/abi/cxx17-amd64/lib"
    RELEASE_DIR="$APP_DIR/release"
    VERSION="35.1.0~kousaka4+precise2"
    LIBC_MIN=2.15
    TARGET_DESC='Ubuntu 12.04 Precise'
    ;;
  jessie)
    BUILD_DIR="$PM_DIR/obj-jessie-x86_64"
    PRIVATE_RUNTIME="$ROOT_DIR/tools/toolchains/gcc-11.5.0-amd64/lib64"
    RELEASE_DIR="$ROOT_DIR/release/jessie"
    VERSION="35.1.0~kousaka5+jessie2"
    LIBC_MIN=2.19
    TARGET_DESC='Debian 8 Jessie'
    MOZCONFIG="${MOZCONFIG:-$APP_DIR/build/jessie-amd64.mozconfig}"
    ;;
  *) echo "usage: $0 amd64 [precise|jessie]" >&2; exit 2 ;;
esac
DEB_DISTRIBUTION="$DISTRO"
export DEB_DISTRIBUTION SOURCE_DATE_EPOCH
export DEB_CHANGELOG_MAINTAINER="Project Kousaka <kousaka@kozume.moe>"
DIST_TARBALL=""
PKG="kousaka-navigator"
STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT

(cd "$APP_DIR" && PM_DIR="$PM_DIR" scripts/apply-branding.sh)
if [[ "${SKIP_BROWSER_PACKAGE:-0}" != 1 ]]; then
  (cd "$PM_DIR" && MOZCONFIG="$MOZCONFIG" ./mach package)
fi
shopt -s nullglob
PACKAGED_TARBALLS=("$BUILD_DIR"/dist/*35.1.0.linux-x86_64-gtk2.tar.xz)
shopt -u nullglob
if [[ ${#PACKAGED_TARBALLS[@]} -ne 1 ]]; then
  echo "Expected one GTK2 amd64 package tarball in $BUILD_DIR/dist, found ${#PACKAGED_TARBALLS[@]}." >&2
  exit 1
fi
DIST_TARBALL="${PACKAGED_TARBALLS[0]}"
for runtime in libstdc++.so.6 libgcc_s.so.1; do
  [[ -f "$PRIVATE_RUNTIME/$runtime" ]] || { echo "Missing private runtime: $runtime" >&2; exit 1; }
done

mkdir -p "$STAGE/root/DEBIAN" "$STAGE/root/usr/lib/$PKG" \
  "$STAGE/root/usr/bin" "$STAGE/root/usr/share/applications" \
  "$STAGE/root/usr/share/icons/hicolor/128x128/apps" \
  "$STAGE/root/usr/share/doc/$PKG"
tar -xJf "$DIST_TARBALL" -C "$STAGE/root/usr/lib/$PKG" --strip-components=1
find "$STAGE/root/usr/lib/$PKG" -type f \( -name '*.so' -o -name '*.so.*' \) \
  -exec strip --strip-unneeded {} +
find "$STAGE/root/usr/lib/$PKG" -type f \( -name '*.so' -o -name '*.so.*' \) \
  -exec chmod 0644 {} +
python3 - "$STAGE/root/usr/lib/$PKG/application.ini" <<'PY'
from pathlib import Path
import sys
p = Path(sys.argv[1])
text = p.read_text()
text = text.replace('Vendor=Moonchild Productions', 'Vendor=Project Kousaka')
text = text.replace('Name=Pale Moon', 'Name=Kousaka Navigator')
text = text.replace('RemotingName=palemoon', 'RemotingName=kousaka-navigator')
p.write_text(text)
PY
install -m 0644 "$PRIVATE_RUNTIME/libstdc++.so.6" "$STAGE/root/usr/lib/$PKG/"
install -m 0644 "$PRIVATE_RUNTIME/libgcc_s.so.1" "$STAGE/root/usr/lib/$PKG/"
strip --strip-unneeded "$STAGE/root/usr/lib/$PKG/libstdc++.so.6" \
  "$STAGE/root/usr/lib/$PKG/libgcc_s.so.1"
install -m 0644 "$APP_DIR/branding/assets/icons/128x128.png" \
  "$STAGE/root/usr/share/icons/hicolor/128x128/apps/$PKG.png"
install -m 0644 "$APP_DIR/branding/assets/NOTICE" "$STAGE/root/usr/share/doc/$PKG/ICON-NOTICE"
install -m 0644 "$APP_DIR/branding/assets/COPYING.LGPL-2.1" "$STAGE/root/usr/share/doc/$PKG/COPYING.LGPL-2.1"
install -m 0644 "$APP_DIR/branding/assets/Crystal_Project_browser.png" "$STAGE/root/usr/share/doc/$PKG/Crystal_Project_browser.png"
install -m 0644 "$APP_DIR/branding/assets/ore-no-imouto/NOTICE" "$STAGE/root/usr/share/doc/$PKG/ORE-NO-IMOUTO-NOTICE"
install -m 0644 "$APP_DIR/branding/assets/ore-no-imouto/COPYING.CC-BY-SA-3.0" \
  "$STAGE/root/usr/share/doc/$PKG/COPYING.CC-BY-SA-3.0"
install -m 0644 "$APP_DIR/branding/assets/ore-no-imouto/kousaka-original.xpi" "$STAGE/root/usr/share/doc/$PKG/kousaka-original.xpi"
install -m 0644 "$APP_DIR/branding/assets/ore-no-imouto/theme-frame.jpg" "$STAGE/root/usr/share/doc/$PKG/ore-no-imouto-theme-frame.jpg"
install -m 0644 "$PM_DIR/TRADEMARK" \
  "$STAGE/root/usr/share/doc/$PKG/PALE-MOON-TRADEMARK-NOTICE"
install -m 0644 "$PM_DIR/platform/TRADEMARK" \
  "$STAGE/root/usr/share/doc/$PKG/GOANNA-TRADEMARK-NOTICE"
install -m 0644 "$APP_DIR/compliance/palemoon-redistribution-terms-2026-12-08.html" \
  "$STAGE/root/usr/share/doc/$PKG/PALE-MOON-REDISTRIBUTION-TERMS-2026-12-08.html"
install -m 0644 "$APP_DIR/branding/assets/about_box.jpg" "$STAGE/root/usr/share/doc/$PKG/about_box.jpg"
install -m 0644 "$APP_DIR/branding/assets/about-background.png" "$STAGE/root/usr/share/doc/$PKG/about-background.png"
install -m 0644 "$ROOT_DIR/tools/src/gcc-11.5.0/COPYING3" \
  "$STAGE/root/usr/share/doc/$PKG/COPYING.GPL-3"
install -m 0644 "$ROOT_DIR/tools/src/gcc-11.5.0/COPYING.RUNTIME" \
  "$STAGE/root/usr/share/doc/$PKG/COPYING.GCC-RUNTIME-EXCEPTION"

cat > "$STAGE/root/usr/bin/kousaka-navigator" <<'EOF'
#!/bin/sh
APP=/usr/lib/kousaka-navigator
LD_LIBRARY_PATH="$APP${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export LD_LIBRARY_PATH
exec "$APP/kousakanavigator" "$@"
EOF
chmod 0755 "$STAGE/root/usr/bin/kousaka-navigator"

cat > "$STAGE/root/usr/share/applications/kousaka-navigator.desktop" <<'EOF'
[Desktop Entry]
Name=Kousaka Navigator
Comment=Web browser
Exec=kousaka-navigator %u
Icon=kousaka-navigator
Terminal=false
Type=Application
Categories=Network;WebBrowser;
MimeType=text/html;application/xhtml+xml;x-scheme-handler/http;x-scheme-handler/https;
StartupNotify=true
EOF
mkdir -p "$STAGE/root/usr/share/man/man1"
cat > "$STAGE/root/usr/share/man/man1/kousaka-navigator.1" <<'MAN'
.TH KOUSAKA-NAVIGATOR 1 "2026" "Kousaka Navigator" "User Commands"
.SH NAME
kousaka-navigator \- GTK2 web browser
.SH SYNOPSIS
.B kousaka-navigator
.RI [ URL ]
.SH DESCRIPTION
Launch Kousaka Navigator and optionally open a URL.
.SH FILES
The browser stores profile data in the user's home directory.
MAN
gzip -n -9 "$STAGE/root/usr/share/man/man1/kousaka-navigator.1"

mkdir -p "$STAGE/root/usr/share/lintian/overrides"
cat > "$STAGE/root/usr/share/lintian/overrides/$PKG" <<'OVERRIDES'
# These codecs are linked into the upstream XUL runtime and are maintained
# through the pinned browser source build, rather than separately loaded.
embedded-library usr/lib/kousaka-navigator/libxul.so: libtheora
embedded-library usr/lib/kousaka-navigator/libxul.so: zlib
embedded-library usr/lib/kousaka-navigator/libxul.so: libjpeg
# The browser expects these chrome and application artwork files in its tree.
image-file-in-usr-lib usr/lib/kousaka-navigator/browser/chrome/icons/default/default16.png
image-file-in-usr-lib usr/lib/kousaka-navigator/browser/chrome/icons/default/default32.png
image-file-in-usr-lib usr/lib/kousaka-navigator/browser/chrome/icons/default/default48.png
image-file-in-usr-lib usr/lib/kousaka-navigator/browser/icons/mozicon128.png
OVERRIDES

cat > "$STAGE/root/DEBIAN/control" <<EOF
Package: $PKG
Version: $VERSION
Section: web
Priority: optional
Architecture: amd64
Maintainer: Project Kousaka <kousaka@kozume.moe>
Homepage: https://github.com/Kousaka-Linux/Navigator
Depends: libc6 (>= $LIBC_MIN), libgtk2.0-0 (>= 2.24), libasound2, libdbus-1-3, libxt6
Description: Kousaka Navigator GTK2 web browser for $TARGET_DESC
 Independently branded browser built against the $TARGET_DESC userspace.
 Includes private GCC C++ runtime libraries and is based on Pale Moon and UXP
 source under their applicable licenses.
EOF

cat > "$STAGE/root/usr/share/doc/$PKG/BUILD-INFO" <<EOF
Kousaka Navigator independent amd64 prerelease package
Upstream Pale Moon commit: 2ff220f69771d9b2c00262119473602387469b0b
Upstream UXP commit: 719b9d6dcde5eb89416e98e59c66d107b44d11c6
Build target: $TARGET_DESC amd64, GTK2; compiler target x86-64/SSE2
Corresponding source: https://github.com/Kousaka-Linux/Navigator/releases
Build toolchain: isolated GCC 11.5.0; private libstdc++/libgcc
AV1 decoder: disabled in this build
Branding: Kousaka Navigator; Pale Moon upstream code is separately licensed.
Icon: Crystal Project browser icon by Everaldo Coelho, LGPL-2.1-or-later;
orange recolor. See ICON-NOTICE and COPYING.LGPL-2.1.
User-Agent product token is KousakaNavigator; Goanna identifies the engine.
About dialog artwork is supplied by Project Kousaka as about_box.jpg, then
converted losslessly to 700x410 PNG for the browser's fixed background slot.
The Project Kousaka release owner authorized this asset for the prerelease;
see the compliance audit for provenance limits.
Theme: Ore no Imouto - Kirino & Ayase, credited to K-rey83, CC BY-SA 3.0.
See ORE-NO-IMOUTO-NOTICE for source and adaptation details.
Bundled private GCC runtime libraries are GPLv3-or-later with the GCC Runtime
Library Exception 3.1; full texts are installed with this package.
Pale Moon Sync is not included: its client and interface are compiled out,
and no Sync service endpoint is configured or shipped.
See PALE-MOON-REDISTRIBUTION-TERMS-2026-12-08.html and the release notes.
EOF

cat > "$STAGE/root/usr/share/doc/$PKG/copyright" <<'EOF'
Format: https://www.debian.org/doc/packaging-manuals/copyright-format/1.0/
Upstream-Name: Kousaka Navigator
Source: https://repo.palemoon.org/MoonchildProductions/Pale-Moon
Comment: Kousaka Navigator modifications and branding are maintained at
 https://github.com/Kousaka-Linux/Navigator. The packaged source bundle and
 about:license page preserve the full component-level notices.

Files: *
Copyright: 2026 Project Kousaka contributors; various upstream contributors
License: Various
 This browser contains multiple separately licensed components. The browser
 source is predominantly MPL-2.0; other files retain their own license terms. Consult
 the packaged browser's about:license page and the exact source bundle for
 file-level copyright and license notices. This file does not relicense those
 components. Debian systems provide the MPL-2.0 text in
 /usr/share/common-licenses/MPL-2.0.

Files: usr/lib/kousaka-navigator/libstdc++.so.6 usr/lib/kousaka-navigator/libgcc_s.so.1
Copyright: GCC contributors and Free Software Foundation
License: GPL-3.0-or-later WITH GCC-exception-3.1
 The GCC runtime libraries are distributed under GPLv3 or later with the GCC
 Runtime Library Exception 3.1. Full license texts are in
 COPYING.GPL-3 and COPYING.GCC-RUNTIME-EXCEPTION; Debian systems also provide
 the GPL text in /usr/share/common-licenses/GPL-3.

Files: usr/share/icons/hicolor/128x128/apps/kousaka-navigator.png
Copyright: Everaldo Coelho (YellowIcon)
License: LGPL-2.1-or-later
Comment: Derived by recoloring Crystal_Project_browser.png; original and
 license text are installed in this directory. Debian systems also provide
 the LGPL-2.1 text in /usr/share/common-licenses/LGPL-2.1.

Files: usr/lib/kousaka-navigator/palemoon/themes/linux/kousaka-theme-frame.jpg usr/share/doc/kousaka-navigator/ore-no-imouto-theme-frame.jpg
Copyright: K-rey83
License: CC-BY-SA-3.0
Comment: Includes an adapted Ore no Imouto lightweight theme header image;
 see ORE-NO-IMOUTO-NOTICE, COPYING.CC-BY-SA-3.0, and kousaka-original.xpi.
EOF

mkdir -p "$RELEASE_DIR"
"$ROOT_DIR/scripts/write-deb-changelog.sh" "$PKG" "$VERSION" "$STAGE/root" \
  "Package Kousaka Navigator with GTK2 and complete source/license notices."
installed_size=$("$ROOT_DIR/scripts/deb-installed-size.sh" "$STAGE/root")
sed -i "/^Architecture:/a Installed-Size: $installed_size" "$STAGE/root/DEBIAN/control"
"$ROOT_DIR/scripts/normalize-deb-root.sh" "$ROOT_DIR" "$STAGE/root"
dpkg-deb --root-owner-group -Zgzip --build "$STAGE/root" "$RELEASE_DIR/${PKG}_${VERSION}_amd64.deb"
(cd "$RELEASE_DIR" && sha256sum "${PKG}_${VERSION}_amd64.deb" > "${PKG}_${VERSION}_amd64.deb.sha256")
echo "Created $RELEASE_DIR/${PKG}_${VERSION}_amd64.deb"
