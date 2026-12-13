#!/bin/bash
# Report ELF ABI floors and suspicious CPU extensions in one or more binaries.
set -euo pipefail
if [ "$#" -lt 1 ]; then echo "usage: $0 ELF..." >&2; exit 2; fi
for file in "$@"; do
  echo "=== $file ==="
  file "$file"
  readelf -l "$file" | sed -n '/interpreter/p'
  readelf --version-info "$file" | grep -oE 'GLIBC_[0-9.]+|GLIBCXX_[0-9.]+' | sort -Vu | tail -20 || true
  objdump -d "$file" | grep -E '\b(v[a-z0-9]+|pblend|crc32|popcnt)[[:space:]]' | head -20 || true
done
