# Kousaka Navigator 35.1.0 · Jessie prerelease 2

Debian 8 Jessie and Kousaka Linux (kirino), amd64 only. The Debian package
version is `35.1.0~kousaka5+jessie2`. It supersedes the first local Jessie
build. Keep the earlier Precise package on Ubuntu 12.04 systems.

The browser retains the orange Crystal icon, Kirino & Ayase Persona,
classic GTK2 interface and extension identity. Sync and the automatic
updater are compiled out. Browser updates are manual. The product token
is KousakaNavigator, including in Firefox compatibility mode.

## Install

Download the DEB and SHA256SUMS to one directory. Verify the file before
installing. Back up your profile before testing an upgrade.

```sh
deb=kousaka-navigator_35.1.0.kousaka5+jessie2_amd64.deb
grep -F "  $deb" SHA256SUMS | sha256sum -c - && sudo dpkg -i "$deb"
kousaka-navigator
```

## Source and attribution

Use `kousaka-navigator_35.1.0.kousaka5+jessie2_source.tar.xz` for the
complete build workspace. Check it against SHA256SUMS, extract it and
read `source/README-SOURCE.md`. GitHub's automatic tag downloads contain
only the project repository. The dedicated asset contains pinned Pale Moon
35.1.0 and UXP trees, Kousaka modifications, artwork, compiler sources
and build recipes. The exporter now carries all three renamed resources
that the original Precise archive missed. A corrected archive for that
older binary is attached to its own release.

Kousaka Navigator is an independent derivative. It has no affiliation
with or endorsement from the Pale Moon project. Preserve the MPL 2.0
and other component notices. See about:license and the package
documentation. The orange icon adapts Everaldo Coelho's Crystal Project
browser icon (LGPL-2.1-or-later). The theme adapts K-rey83's Kirino &
Ayase Persona (CC BY-SA 3.0). The separate About image is supplied for
this prerelease without a broader grant of reuse rights.

## Verified on this revision

- A clean build from the exported browser and UXP sources completed. The
  highest referenced GLIBC symbol version among 22 ELF files was 2.17.
  The package requires Jessie glibc 2.19.
- A disposable Jessie amd64 root upgraded from jessie1 to jessie2, passed
  dependency checks, purged the package and installed it again.
- Native and Firefox-compatible modes passed under Xvfb. The same local
  page also passed under QEMU with post-SSE2 SIMD masked. Tests exercised
  JavaScript, CSS layout, WAV loading, the HTTP identity and a trusted
  local HTTPS endpoint. Wrong-host and untrusted certificates were rejected.
- The packaged About resources, theme, search definition, first-run bookmarks
  and application identity passed inspection. Sync resources were absent.

These are smoke checks. They do not cover all engine code paths. The
upstream automated suite, live websites, existing-profile behavior,
extensions, real audio output, video and physical graphics still need
separate validation for this build.

## Hardware checklist

- Start on a clean profile and an existing profile. Check first-run
  bookmarks, About, the new tab page, error text and absence of Sync.
- Check normal and Firefox-compatible user agents and an existing extension.
- Try ordinary browsing, HTTPS, JavaScript-heavy sites, scrolling and
  multiple tabs. Record responsiveness separately from whether a page loads.
- Check video playback, controls, sound, codec and CPU load on the Dell.
  Include software rendering and accelerated graphics when available.
- Relaunch and confirm profile persistence. Report any crash or rendering
  issue with the CPU, GPU, display driver and package version.

The previous Jessie build ran on the Dell. This revision remains a
prerelease pending physical testing. YouTube JavaScript has been slow.
AV1 is disabled. Legacy operating systems carry security risks even
with a newer browser. Report Navigator problems to the Kousaka repository.
