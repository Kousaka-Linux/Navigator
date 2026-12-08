#!/usr/bin/env bash
set -euo pipefail

APP_DIR="$(cd "$(dirname "$0")/.." && pwd)"
ROOT_DIR="$(cd "$APP_DIR/../.." && pwd)"
PM_DIR="$APP_DIR/upstream/palemoon"
VERSION="${1:-35.1.0~kousaka4+precise1}"
RELEASE_DIR="$APP_DIR/release"
STAGE="$(mktemp -d)"
trap 'python3 -c "import shutil,sys; shutil.rmtree(sys.argv[1], ignore_errors=True)" "$STAGE"' EXIT

if [[ ! -e "$PM_DIR/.git" || ! -e "$PM_DIR/platform/.git" ]]; then
  echo "The Pale Moon checkout and pinned UXP submodule are required." >&2
  exit 1
fi
PM_COMMIT="$(git -C "$PM_DIR" rev-parse HEAD)"
UXP_COMMIT="$(git -C "$PM_DIR/platform" rev-parse HEAD)"
OUT="$RELEASE_DIR/kousaka-navigator_${VERSION}_source.tar.xz"
mkdir -p "$STAGE/source/apps/navigator/upstream/palemoon" \
  "$STAGE/source/scripts" "$STAGE/source/buildenv/precise" \
  "$STAGE/source/tools/src" "$RELEASE_DIR"

export_tree_with_working_changes() {
  local repo="$1" target="$2" commit="$3" patch_file="$4"
  git -C "$repo" archive --format=tar "$commit" | tar -xf - -C "$target"
  git -C "$target" init -q
  git -C "$target" config user.name "Kousaka source snapshot"
  git -C "$target" config user.email "snapshot@invalid"
  git -C "$target" add -A
  git -C "$target" -c commit.gpgsign=false commit -qm "Pinned upstream baseline"
  git -C "$repo" diff --ignore-submodules=all --binary --no-ext-diff "$commit" > "$patch_file"
  if [[ -s "$patch_file" ]]; then
    git -C "$target" apply --binary "$patch_file"
  fi
  python3 -c 'import shutil,sys; shutil.rmtree(sys.argv[1])' "$target/.git"
}

export_tree_with_working_changes "$PM_DIR" "$STAGE/source/apps/navigator/upstream/palemoon" \
  "$PM_COMMIT" "$STAGE/palemoon-working.patch"
mkdir -p "$STAGE/source/apps/navigator/upstream/palemoon/platform"
export_tree_with_working_changes "$PM_DIR/platform" "$STAGE/source/apps/navigator/upstream/palemoon/platform" \
  "$UXP_COMMIT" "$STAGE/uxp-working.patch"
if [[ -f "$PM_DIR/palemoon/themes/linux/kousaka-theme-frame.jpg" ]]; then
  install -m 0644 "$PM_DIR/palemoon/themes/linux/kousaka-theme-frame.jpg" \
    "$STAGE/source/apps/navigator/upstream/palemoon/palemoon/themes/linux/kousaka-theme-frame.jpg"
fi

cp -a "$APP_DIR/README.md" "$APP_DIR/BRANDING.md" \
  "$APP_DIR/RELEASE-READINESS.md" "$APP_DIR/COMPLIANCE-AUDIT.md" \
  "$APP_DIR/RELEASE-NOTES-35.1.0-pre1.md" "$APP_DIR/SOURCE-BUILDING.md" \
  "$STAGE/source/apps/navigator/"
cp -a "$APP_DIR/config" "$APP_DIR/patches" "$APP_DIR/scripts" \
  "$APP_DIR/packaging" "$APP_DIR/branding" "$APP_DIR/compliance" \
  "$STAGE/source/apps/navigator/"
for file in build-gcc-cross.sh precise-build-deps.sh normalize-sysroot-links.py check-elf-compat.sh probe-private-cxx17.sh stage-precise-build-tools.sh; do
  if [[ -f "$ROOT_DIR/scripts/$file" ]]; then
    install -m 0644 "$ROOT_DIR/scripts/$file" "$STAGE/source/scripts/$file"
  fi
done
install -m 0644 "$ROOT_DIR/buildenv/precise/setup.sh" \
  "$ROOT_DIR/buildenv/precise/README.md" "$STAGE/source/buildenv/precise/"
install -m 0644 "$ROOT_DIR/tools/src/gcc-11.5.0.tar.xz" \
  "$ROOT_DIR/tools/src/gcc-11.5.0.sha512" \
  "$ROOT_DIR/tools/src/yasm-1.3.0.tar.gz" "$STAGE/source/tools/src/"

PM_STATUS="$(git -C "$PM_DIR" status --porcelain --untracked-files=all | wc -l | tr -d ' ')"
UXP_STATUS="$(git -C "$PM_DIR/platform" status --porcelain --untracked-files=all | wc -l | tr -d ' ')"
PACKAGE="$RELEASE_DIR/kousaka-navigator_${VERSION}_amd64.deb"
PACKAGE_SHA="not-built"
if [[ -f "$PACKAGE" ]]; then PACKAGE_SHA="$(sha256sum "$PACKAGE" | awk '{print $1}')"; fi
GCC_VERSION="$("$ROOT_DIR/tools/toolchains/gcc-11.5.0-amd64/bin/x86_64-linux-gnu-gcc" --version | head -1)"
YASM_VERSION="$("$ROOT_DIR/tools/host/amd64/bin/yasm" --version | head -1)"
ROOT_COMMIT="$(git -C "$ROOT_DIR" rev-parse HEAD)"
cat > "$STAGE/source/SOURCE-MANIFEST.txt" <<EOF
Kousaka Navigator source correspondence bundle
Product/package version: $VERSION
Package architecture: amd64 only
Pale Moon source base commit: $PM_COMMIT
UXP source base commit: $UXP_COMMIT
Pale Moon source working-tree delta entries: $PM_STATUS
UXP source working-tree delta entries: $UXP_STATUS
Workspace recipe commit: $ROOT_COMMIT
Target: Ubuntu 12.04 Precise amd64, GTK 2.24, glibc 2.15, SSE2 baseline
Compiler: $GCC_VERSION
Assembler: $YASM_VERSION
Pinned GCC 11.5.0 source archive and checksum: tools/src/
Pinned Yasm 1.3.0 source archive and hash are recorded in apps/navigator/scripts/build-yasm.sh
Package SHA-256: $PACKAGE_SHA
Build recipe: apps/navigator/scripts/build.sh amd64, then
  apps/navigator/packaging/build-deb.sh amd64
The exact upstream source and UXP submodule contents are included under
apps/navigator/upstream/palemoon/. Local branding and compatibility changes
are present in the frozen source tree. Project recipes and original artwork
and license notices are under apps/navigator/.

Validation status: WSLg and QEMU CPU emulation. The user confirmed branding,
web browsing, and media playback in WSLg. A QEMU CPU profile restricted to
SSE2 launched the browser and rendered its Kousaka project home page. Stock
Precise physical hardware testing remains outstanding. This bundle does not
imply upstream endorsement or grant rights to third-party trademarks. The
independent source and binary distribution assessment is documented in
apps/navigator/COMPLIANCE-AUDIT.md.
EOF

cat > "$STAGE/source/README-SOURCE.txt" <<'EOF'
This is the frozen source corresponding to the Kousaka Navigator amd64 prerelease
package identified in SOURCE-MANIFEST.txt. It contains the exact Pale Moon
source base, the pinned UXP submodule source, the local source changes, project
build configuration, patches, and required branding assets. The included
apps/navigator/README.md is the project's user-facing README. The source tree
is arranged as a build workspace; see apps/navigator/SOURCE-BUILDING.md.

For licensing, consult the about:license sources, third-party artwork notices,
and apps/navigator/COMPLIANCE-AUDIT.md. The source archive does not grant rights
to Pale Moon or other third-party trademarks and does not imply upstream
endorsement.
EOF

mkdir -p "$STAGE/source/patches"
install -m 0644 "$STAGE/palemoon-working.patch" "$STAGE/source/patches/palemoon-working-tree.patch"
install -m 0644 "$STAGE/uxp-working.patch" "$STAGE/source/patches/uxp-working-tree.patch"
OUT_TMP="$STAGE/$(basename "$OUT")"
tar --sort=name --mtime='UTC 2026-12-08' --owner=0 --group=0 --numeric-owner \
  --format=gnu -cf - -C "$STAGE" source | xz -T4 -6 > "$OUT_TMP"
install -m 0644 "$OUT_TMP" "$OUT"
(cd "$RELEASE_DIR" && sha256sum "$(basename "$OUT")" > "$(basename "$OUT").sha256")
echo "Created $OUT"
echo "Created $OUT.sha256"
