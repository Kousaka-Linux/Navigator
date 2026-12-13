#!/bin/sh
# Print Debian Policy Installed-Size in KiB for a staged package root.
set -eu

if [ "$#" -ne 1 ] || [ ! -d "$1" ]; then
	printf 'Usage: %s PACKAGE_ROOT\n' "$0" >&2
	exit 2
fi

package_root=$1
find "$package_root" -mindepth 1 -path "$package_root/DEBIAN" -prune -o \
	-printf '%y %s\n' |
	awk '$1 == "f" || $1 == "l" { size += int(($2 + 1023) / 1024); next }
	     { size += 1 }
	     END { print size + 0 }'
