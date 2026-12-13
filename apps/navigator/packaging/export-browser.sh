#!/usr/bin/env bash
# Export a clean, patched browser and UXP tree without object files or Git state.
set -euo pipefail
app=$(cd "$(dirname "$0")/.." && pwd)
pm=${PM_DIR:-$app/build/palemoon-jessie}
out=${1:?specify an empty export directory}
mkdir -p "$out"
out=$(realpath "$out")
test ! -e "$out/apps/navigator/upstream/palemoon"
mkdir -p "$out/patches"
dst="$out/apps/navigator/upstream/palemoon"
extras=(palemoon/base/content/kousaka.xhtml
        palemoon/locales/en-US/chrome/browser/kousaka.dtd
        palemoon/locales/en-US/searchplugins/duckduckgo-kousaka.xml
        palemoon/themes/linux/kousaka-theme-frame.jpg)
for part in palemoon uxp;do
  repo=$pm target=$dst pin=2ff220f69771d9b2c00262119473602387469b0b
  if [[ $part == uxp ]];then
    repo=$pm/platform target=$dst/platform pin=719b9d6dcde5eb89416e98e59c66d107b44d11c6
  fi
  test "$(git -C "$repo" rev-parse HEAD)" = "$pin"
  while IFS= read -r -d '' path;do
    if [[ $part != palemoon ]] || ! printf '%s\n' "${extras[@]}" |grep -Fxq -- "$path";then
      echo "Review untracked source before export: $path" >&2; exit 1
    fi
  done < <(git -C "$repo" ls-files --others --exclude-standard -z)
  mkdir -p "$target"
  git -C "$repo" archive "$pin" | tar -xf - -C "$target"
  patch="$out/patches/$part-working-tree.patch"
  git -C "$repo" diff --ignore-submodules=all --binary --no-ext-diff "$pin" >"$patch"
  git -C "$target" init -q
  if [[ -s $patch ]];then git -C "$target" apply --whitespace=nowarn "$patch";fi
  rm -rf -- "$target/.git"
  echo "$part $pin" >> "$out/patches/upstream-pins"
done
for path in "${extras[@]}";do
  install -Dm644 "$pm/$path" "$dst/$path"
  cmp "$pm/$path" "$dst/$path"
done
grep -Fxq 'UAName=KousakaNavigator' "$dst/palemoon/app/application.ini"
test -x "$dst/mach" && test -x "$dst/platform/mach"
