# Build Kousaka Navigator 35.1.0 for Debian Jessie amd64

Use the [pre2 release](https://github.com/Kousaka-Linux/Navigator/releases/tag/v35.1.0-pre2)
and download the named `_source.tar.xz` asset and SHA256SUMS. The Git
checkout contains the recipes and artwork. The release bundle adds both
browser trees, the patched sources, source inputs for the private GCC
runtime, Yasm and a package manifest. GitHub's generic tag archive omits
those inputs.

```sh
file=kousaka-navigator_35.1.0.kousaka5+jessie2_source.tar.xz
grep -F "  $file" SHA256SUMS | sha256sum -c - &&
tar -xJf "$file" && cd source
sha256sum --quiet -c FILES.sha256
cat SOURCE-MANIFEST.txt
```

Use a path without spaces. Run the following commands from `source/` on a
modern x86-64 Linux host. Have GCC and G++, GNU make, binutils, Python 3
with venv, autoconf 2.13, pkg-config, zlib development files, patch, Perl,
Git, file, zip, unzip, tar, xz, gzip, bzip2, dpkg-dev, curl and ccache
available. The resource check also needs the Python brotli module.

## Build environment

Supply a dedicated Debian 8 amd64 root at `buildenv/jessie/amd64` with
authenticated APT sources. Use a disposable copy of a working Jessie
installation or prepare one using your signed mirror and trusted keyring.
For example, with JESSIE_MIRROR and JESSIE_KEYRING set for a signed
mirror serving the jessie suite, run

```sh
sudo debootstrap --arch=amd64 --variant=minbase --no-merged-usr \
  --keyring="$JESSIE_KEYRING" jessie buildenv/jessie/amd64 "$JESSIE_MIRROR"
```

Ensure the root also trusts that key for APT. Skip debootstrap if you
already have a suitable root. The preparation script installs development
packages inside it and normalizes absolute symlinks. Never run this on a
live installation. Compare the versions to `sysroot-packages.tsv`, an
inventory of the release sysroot, which also contains desktop and test
packages unrelated to compilation.

```sh
sudo apps/navigator/scripts/prepare-jessie.sh
apps/navigator/scripts/build-jessie-gcc.sh
apps/navigator/scripts/build-yasm.sh
```

The release reused the project's isolated GCC 11.5.0 toolchain originally
built for the earlier Precise baseline. The browser compiler and linker
use the Jessie sysroot explicitly. The original cross-compiler recipe is
in `scripts/build-gcc-cross.sh`. The Jessie GCC recipe uses the same
sources and configuration with a Jessie sysroot. Rebuilding that compiler
can change the private runtime bytes. Toolchain rebuilds and browser build
timestamps can affect checksums. No bit-identical build claim is made.

## Browser and DEB

The frozen tree already contains the modifications, including files added
during branding. Do not reapply the supplemental Git diffs. UXP lives at
`apps/navigator/upstream/palemoon/platform`. The branding step is repeatable.

```sh
export PM_DIR="$PWD/apps/navigator/upstream/palemoon"
JOBS=6 apps/navigator/scripts/build-jessie-amd64.sh
apps/navigator/packaging/build-deb.sh amd64 jessie
```

Use a clean output directory. The DEB and checksum appear in
`release/jessie/`. The internal Debian version uses a tilde, while the
GitHub asset name uses a period. To check the installed resources against
their sources, extract the DEB with dpkg-deb and run

```sh
dpkg-deb -x release/jessie/*_amd64.deb check-root
apps/navigator/packaging/check-resources.py "$PM_DIR" check-root/usr/lib/kousaka-navigator
```

The optional `tests/jessie-smoke.sh` under `apps/navigator` expects three
arguments, a Jessie test root with browser dependencies, a second Jessie
root containing certutil and the candidate DEB. Run it with sudo on an
isolated Linux test host with overlayfs, unshare, Xvfb, xdotool, a static
qemu-x86_64, Python 3 and OpenSSL. It uses a private network namespace,
a disposable overlay, fresh profiles and temporary certificate fixtures.

For an older Precise binary, follow the instructions attached to its
[original prerelease](https://github.com/Kousaka-Linux/Navigator/releases/tag/v35.1.0-pre1).
