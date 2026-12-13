# Kousaka Navigator on Debian Jessie

The Linux release target is Debian 8 Jessie amd64 and Kousaka Linux
(kirino), with GTK 2.24, glibc 2.19 and an SSE2 baseline. The first
Precise release is preserved for existing users. Its build results
belong to that release.

## Where is the browser?

The public Git repository holds the branding, recipes, audit history
and packaging. For a complete checkout of a released browser, extract
the matching source bundle from [Releases](https://github.com/Kousaka-Linux/Navigator/releases).
Start in its `source/` directory and follow [SOURCE-BUILDING.md](SOURCE-BUILDING.md).

| Path relative to this directory | Contents |
| --- | --- |
| `upstream/palemoon` | Browser build root in an extracted release |
| `upstream/palemoon/palemoon` | Browser application and GTK2 chrome |
| `upstream/palemoon/platform` | Matching UXP engine and NSS |
| `branding` and `compliance` | Artwork, attribution, license texts and historical terms |
| `config`, `scripts` and `patches` | Compiler options, branding and platform changes |
| `packaging` and `tests` | DEB and source export, resource verification and smoke tests |

## Maintainers

Use `PM_DIR` to point at an independent checkout. The Jessie builder
also recognizes `build/palemoon-jessie`. Do not mix the object directories
for different platforms. Use `scripts/build-jessie-amd64.sh` and
`packaging/build-deb.sh amd64 jessie`. The older `scripts/build.sh` and
`scripts/configure.sh` are historical Precise recipes.

Run `packaging/build-source-bundle.sh` from a release workspace containing
both Git checkouts at the recorded pins, the built package and the compiler
source inputs. The exporter checks modified paths and explicitly carries
the renamed resources and theme. Review any untracked files before adding
them to the export list. Check the extracted archive and packaged resources
before publication. See [RELEASE-READINESS.md](RELEASE-READINESS.md).
