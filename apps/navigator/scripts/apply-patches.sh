#!/bin/bash
# Apply the tracked Kousaka compatibility patches to the pinned Pale Moon tree.
set -euo pipefail
APP_DIR="$(cd "$(dirname "$0")/.." && pwd)"
PM_DIR="${PM_DIR:-$APP_DIR/upstream/palemoon}"
PATCH_FILE="$APP_DIR/patches/0001-nss-secure-env-precise.patch"
MARKER="Precise's glibc predates secure_getenv"
if [ ! -f "$PM_DIR/platform/security/nss/lib/freebl/stubs.c" ]; then
  echo "Pale Moon source checkout is missing or incomplete: $PM_DIR" >&2
  exit 1
fi
if grep -Fq "$MARKER" "$PM_DIR/platform/security/nss/lib/freebl/stubs.c"; then
  exit 0
fi
patch --forward -p1 -d "$PM_DIR" < "$PATCH_FILE"
