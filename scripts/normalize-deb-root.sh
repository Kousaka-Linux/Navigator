#!/bin/sh
# Normalize staged package timestamps for repeatable dpkg-deb output.
set -eu

if [ "$#" -ne 2 ] || [ ! -d "$2" ]; then
	printf 'Usage: %s REPOSITORY_ROOT PACKAGE_ROOT\n' "$0" >&2
	exit 2
fi

repository_root=$1
package_root=$2
if [ -n "${SOURCE_DATE_EPOCH:-}" ]; then
	epoch=$SOURCE_DATE_EPOCH
else
	epoch=$(git -C "$repository_root" log -1 --format=%ct 2>/dev/null || true)
	[ -n "$epoch" ] || epoch=0
fi
case "$epoch" in
	''|*[!0-9]*) printf 'SOURCE_DATE_EPOCH must be a nonnegative integer\n' >&2; exit 2 ;;
esac

find "$package_root" -exec touch -h -d "@$epoch" {} +
