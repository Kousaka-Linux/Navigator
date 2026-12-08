# Rebuilding the Navigator prerelease

The corresponding-source archive is arranged as a build workspace. Extract it
and enter `source/`; `apps/navigator`, `scripts`, `buildenv`, and `tools/src`
are in the paths expected by the included recipes.

The archive includes the exact Pale Moon and UXP sources, local patches and
branding assets, GCC 11.5.0 and Yasm 1.3.0 source archives, compatibility
scripts, and the Debian package recipe. The compiler toolchain and Precise
sysroot are generated locally rather than bundled as binary build products.

On an x86_64 Linux build host, bootstrap the isolated Precise roots and install
the documented dependencies:

```sh
sudo buildenv/precise/setup.sh
sudo schroot -c precise-amd64 -u root -- bash -s < scripts/precise-build-deps.sh
```

Install the host build prerequisites needed by GCC and Yasm, then build the
isolated compiler, its private runtime libraries, and Yasm:

```sh
./scripts/build-gcc-cross.sh amd64
./scripts/probe-private-cxx17.sh amd64
./apps/navigator/scripts/build-yasm.sh
```

Build and package Navigator:

```sh
./apps/navigator/scripts/build.sh amd64
./apps/navigator/packaging/build-deb.sh amd64
```

These recipes preserve Ubuntu 12.04 as the target userspace. They do not
upgrade the host or replace target system libraries. Exact source revisions,
build inputs, package hash, and known validation limits are in
`SOURCE-MANIFEST.txt`.
