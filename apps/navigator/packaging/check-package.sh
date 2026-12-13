#!/bin/bash
# Static release gates. Supply a DEB and the exported browser root.
set -euo pipefail
export LC_ALL=C
here=$(dirname "$(realpath "$0")")
deb=$(realpath "$1")
browser=$(realpath "$2")
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
[[ $(dpkg-deb -f "$deb" Version) == '35.1.0~kousaka5+jessie2' ]]
[[ $(dpkg-deb -f "$deb" Architecture) == amd64 ]]
[[ $(dpkg-deb -f "$deb" Installed-Size) =~ ^[1-9][0-9]+$ ]]
dpkg-deb -x "$deb" "$tmp"
pkg="$tmp/usr/lib/kousaka-navigator"
docs="$tmp/usr/share/doc/kousaka-navigator"
test -x "$tmp/usr/bin/kousaka-navigator"
test -x "$pkg/kousakanavigator"
for name in COPYING.{LGPL-2.1,CC-BY-SA-3.0,GPL-3,GCC-RUNTIME-EXCEPTION} \
    BUILD-INFO copyright ICON-NOTICE ORE-NO-IMOUTO-NOTICE GOANNA-TRADEMARK-NOTICE \
    PALE-MOON-TRADEMARK-NOTICE; do test -s "$docs/$name";done
grep -Fxq 'Name=Kousaka Navigator' "$tmp/usr/share/applications/kousaka-navigator.desktop"
"$here/check-resources.py" "$browser" "$pkg"
python3 - "$pkg" <<'PY'
from pathlib import Path
import subprocess, sys, re
files = []
versions = set()
for p in Path(sys.argv[1]).rglob('*'):
    if not p.is_file():
        continue
    with p.open('rb') as f:
        header = f.read(20)
    if header[:4] != b'\x7fELF':
        continue
    if header[4:6] != bytes([2,1]) or header[18:20] != bytes([62,0]):
        sys.exit('unexpected machine '+p.name)
    files.append(p.name)
    info = subprocess.check_output(['readelf','-VW',p], text=True)
    versions.update(tuple(map(int,s.split('.'))) for s in re.findall(r'GLIBC_([0-9.]+)',info))
    dynamic = subprocess.check_output(['readelf','-dW',p], text=True)
    if any(dep in dynamic for dep in ['libgtk-3.', 'libgtk-4.', 'libQt', '/home/']):
        sys.exit('unexpected dependency or path '+p.name)
if not {'libxul.so','libgcc_s.so.1','libstdc++.so.6','kousakanavigator'} <= set(files):
    sys.exit('incomplete package')
print(len(files),'ELF files. Highest GLIBC symbol version', '.'.join(map(str,max(versions))))
if max(versions) > (2,19):
    sys.exit('exceeds Jessie ABI')
PY
