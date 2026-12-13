#!/bin/sh
# Write a reproducible Debian changelog into a staged binary package.
set -eu

if [ "$#" -ne 4 ] || [ ! -d "$3/usr/share/doc/$1" ]; then
	printf 'Usage: %s PACKAGE VERSION PACKAGE_ROOT SUMMARY\n' "$0" >&2
	exit 2
fi

package=$1
version=$2
package_root=$3
summary=$4
distribution=${DEB_DISTRIBUTION:-precise}
epoch=${SOURCE_DATE_EPOCH:-0}
case "$epoch" in
	''|*[!0-9]*) printf 'SOURCE_DATE_EPOCH must be a nonnegative integer\n' >&2; exit 2 ;;
esac

doc_dir="$package_root/usr/share/doc/$package"
# Native package versions have no Debian revision separator.
case "$version" in
	*-*) changelog="$doc_dir/changelog.Debian" ;;
	*) changelog="$doc_dir/changelog" ;;
esac
date_string=$(date -u -R -d "@$epoch")
cat > "$changelog" <<EOF
$package ($version) $distribution; urgency=medium

  * $summary

 -- ${DEB_CHANGELOG_MAINTAINER:-Alexis Estherose <alexis@estherose.online>}  $date_string
EOF
gzip -n -9 "$changelog"
