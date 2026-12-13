# Jessie release gates

This checklist applies to 35.1.0 pre2, Debian Jessie amd64. Record results
in the release notes. The original Precise notes are historical.

## Freeze

1. Verify the full source pins in [BRANDING.md](BRANDING.md). Check the
   platform gitlink and both working trees. Keep build objects outside
   the export. Review any files missed by a tracked diff.
2. Apply the branding recipe and use `packaging/export-browser.sh` to
   populate an empty directory. Archive and extract that tree into a new
   workspace before building. Follow [SOURCE-BUILDING.md](SOURCE-BUILDING.md).
3. Confirm the package metadata, runtime libraries, glibc symbol floor,
   artwork notices, disabled Sync, all four app identity fields, first-run
   bookmarks, search definition and credits. Inspect the installed DEB,
   including both optimized resource archives.
4. Verify the Debian package corresponds to the frozen inputs. Generate the
   release asset with `packaging/build-source-bundle.sh` in the original
   maintainer workspace. Compare the freshly extracted browser trees with
   the clean pre-build export. Check FILES.sha256, both pins and the binary
   digest. Run the resource check again on the extraction.

## Runtime

Use a disposable Jessie root. Test installation, upgrade from the local
Jessie package, removal, reinstall and dependency resolution. Exercise
both native and Firefox-compatible HTTP identity, JavaScript, CSS, audio
loading, valid TLS and rejection of an untrusted issuer and wrong hostname.
Repeat the browser smoke test under QEMU with extensions beyond SSE2 masked.
Optional optimized routines may remain in the binary. Single-page tests
cannot establish the behavior of every JIT, decoder or graphics path.

Retain prerelease status until real hardware has been checked with these
specific bytes. Earlier WSLg and Dell results belong to earlier packages.
Run the [manual checklist](RELEASE-NOTES-35.1.0-pre2.md) and log any
skips or regressions. The upstream automated test suite is disabled in
the release configuration.

## Publish

Use an authorized GitHub draft with the reviewed Git commit, new release
tag, amd64 DEB, dedicated corresponding source archive, attribution,
release notes and SHA256SUMS. Download and verify before making it a
prerelease. Do not replace existing public assets. The old Precise release
has a separate corrected source-r2 archive for its existing binary.
