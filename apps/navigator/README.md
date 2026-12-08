# Kousaka Navigator

This directory contains Navigator-specific work: the Pale Moon source checkout,
its Precise configuration and compatibility patch, Kousaka branding, build and
package scripts, and local browser packages. The source checkout and generated
build products are local-only and ignored by the repository.

## Build

The shared Precise chroots and isolated compiler/toolchain live at the project
root. Once the amd64 toolchain and staged Yasm are available, build with:

```sh
apps/navigator/scripts/build.sh amd64
```

The i386 configuration is available through `apps/navigator/scripts/build.sh i386`;
an i386 release package is not yet available. Build the current local
amd64 Debian package with:

```sh
apps/navigator/packaging/build-deb.sh
```

The package script runs Pale Moon's `mach package` step by default. Set
`SKIP_BROWSER_PACKAGE=1` only when repackaging an already-built matching
`dist/bin` tree with updated Debian metadata; the source archive manifest records
the package and browser source correspondence.

Packages and checksums are written to `apps/navigator/release/`. They are
local build outputs; authorized GitHub prerelease assets are published
separately. Branding and manual-test details are in [BRANDING.md](BRANDING.md);
shared compatibility and project status are in [the progress record](../../docs/PROGRESS.md).

## Layout

- `upstream/palemoon/`: local Pale Moon checkout and generated object trees
- `config/`, `patches/`: Navigator build settings and Precise compatibility
- `branding/`: app artwork, attribution, and browser branding assets
- `scripts/`, `packaging/`: Navigator build and Debian package recipes
- `build/`: generated i386 configuration and package inspection data
- `release/`: local Navigator `.deb` files and checksums
- `source-assets/`: original locally supplied artwork inputs
