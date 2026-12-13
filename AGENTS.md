# Kousaka Navigator contributor instructions

These rules apply to every platform, branch and distribution format in this
repository. Read the root README, then the following records under
`apps/navigator/` before changing the browser or preparing a release.

- [Branding](apps/navigator/BRANDING.md)
- [Compliance audit](apps/navigator/COMPLIANCE-AUDIT.md)
- [Release checks](apps/navigator/RELEASE-READINESS.md)
- [Source bundle layout](apps/navigator/SOURCE-BUILDING.md)

Those records describe particular builds. Never transfer their test results,
artwork permissions or compatibility claims to another release by assumption.
Preserve the README's voice, credits and history. Kirino, Ayase, orange and
the classic desktop experience are intentional.

## Work from source

- Build Kousaka Navigator independently from maintained Pale Moon and UXP
  source. Pin both full commits, including the matching platform submodule.
  For an existing release start with its verified frozen source bundle. This
  Git checkout alone may omit upstream trees and shared build infrastructure.
  Never repackage or patch an official upstream executable.
- Keep compatibility patches small, reviewable and reproducible. Record the
  origin, revision, license and adaptations of borrowed patches, including
  work from other legacy browser forks. Preserve attribution. Do not import
  another project's branding, credentials, update channels or binaries.
- Keep target-specific patches, configurations, objects and packaging separate.
  Preserve the Linux GTK2 build and existing profiles. Avoid unrelated UI and
  OS changes. Keep generated trees, private keys and local profiles out of Git.
  Commit the scripts and inputs needed to reproduce every intentional change.

## Identity is a release gate

Use the following identity in the built product. Check generated files and
the packaged executable as well as the build configuration.

| Setting | Required value |
| --- | --- |
| application.ini Name | Kousaka Navigator |
| application.ini Vendor | Project Kousaka |
| application.ini UAName and MOZ_APP_UA_NAME | KousakaNavigator |
| application.ini RemotingName | kousaka-navigator |
| MOZ_APP_BASENAME | KousakaNavigator |
| MOZ_APP_VENDOR | Kousaka |
| Project, support and releases | https://github.com/Kousaka-Linux/Navigator and its issues and releases pages |

- No Pale Moon, New Moon, Moonchild or unofficial upstream product branding.
  Audit the executable, embedded resources, UI, first-run pages, default
  bookmarks, error pages, installers, paths, launchers, file associations,
  profile/cache roots and uninstall entries. On Windows inspect PE icons and
  version strings, shortcuts, registry entries and default-browser registration.
  Never overwrite another browser's registration or take over its profile.
- Keep factual Pale Moon and UXP attribution, non-affiliation language,
  copyright, license and trademark notices. Preserve the opaque application
  GUID for extension compatibility. Review internal identifiers, preference
  filenames and blocklist entries individually. Never globally replace names.
- Keep the KousakaNavigator product token in normal and Firefox-compatible
  modes. Audit per-site overrides for upstream product tokens. Use truthful
  platform and architecture fields. Goanna identifies the engine only.
  Preserve its trademark notice. Do not change identity to satisfy a browser
  detection site, even if it thinks we're Netscape.
- Compile Sync out entirely. Check for services/sync, weave/sync, menus,
  preferences, setup pages and network calls. Do not restore upstream Sync.
  Review all default service URLs, including updates, add-ons and telemetry.
  Do not use services requiring authorization without documented permission.
  Never point updates at upstream browser binaries. Preserve security services
  where authorized and document any loss of protection.

## Artwork, licensing and source availability

- Keep the orange Crystal Project icon, original and modification notice.
  Credit Everaldo Coelho (YellowIcon), Wikimedia Commons, LGPL-2.1-or-later.
  Use conventional image tools for conversions and recoloring. No AI artwork.
- Preserve the Kirino & Ayase default lightweight theme, credited to K-rey83
  for “ore no imouto - Kirino & Ayase” 2.0. Retain source XPI, source link,
  adapted assets, changes, attribution and CC BY-SA 3.0 terms. Do not install
  the WebExtension. Keep the theme user-selectable.
- The separate 700×410 About artwork has a release-specific authorization.
  Do not assign it the theme license. Confirm coverage for new distributions
  or use cleared artwork before shipping. Preserve original and derived files.
- Keep MPL-covered source available under MPL 2.0. Retain upstream notices,
  about:license, third-party terms, complete applicable license texts and
  runtime exceptions. Audit redistributability of every shipped runtime,
  installer component, font, codec and asset. Never bundle proprietary SDK
  files without redistribution rights. Record concrete unresolved issues.
- Preserve dated upstream terms and checksums under `apps/navigator/compliance/`.
  Record changes separately. Distinguish independent source builds, trademarks,
  services and official binary distribution when reviewing the terms.

## Compatibility and security

- Preserve classic XUL chrome, extensions, native controls, software rendering
  and modest hardware requirements. No Electron or Chromium shell. Keep SSE2
  as the maximum mandatory x86 SIMD baseline, including libraries, installer,
  JIT and media paths. Guard optional newer instructions with runtime checks.
- Retain maintained NSS, certificate trust, hostname and chain validation,
  secure randomness and signature checks. Never disable checks, downgrade TLS
  or turn off a security mitigation just to make a test pass. Record blockers.
  Never require replacing system libraries or installing an OS-wide shim.
- For XP and Vista, record the exact edition, service pack, architecture,
  prerequisites and toolchain tested for each. Inspect PE machine and subsystem
  versions, direct and delayed imports and transitive DLL/CRT dependencies.
  Guard newer APIs and test fallback paths. Isolate private runtime files.
  Keep platform-specific changes out of shared defaults where practical.
  A successful build, Wine run or later Windows launch cannot establish XP
  or Vista support. Claim only what ran on that specific target.

## Before handing off or releasing

1. Build from pinned inputs. Inspect the actual installer and unpacked payload,
   including compressed chrome, branding and shipped DLLs. Test clean install,
   upgrade, uninstall and profile preservation. Create a real empty profile
   directory for first-run checks. Use a separate existing profile for upgrades.
2. Check About, help, first run, bookmarks, new tab, a failed connection,
   theme, UA modes, extension loading and absence of Sync. Test valid HTTPS
   and expected rejection of wrong-host and untrusted certificates. Exercise
   JS, CSS, media playback, multiple tabs, software graphics and SSE2-only
   execution. Record performance issues separately from functional success.
3. Update the build instructions, validation matrix, release notes and audit.
   Distinguish build, static, emulated, VM and physical hardware evidence.
   Report failures, skipped tests and remaining risks. Keep unvalidated ports
   experimental and prerelease until target hardware validation and approval.
4. For each distributed binary, freeze the exact complete corresponding source,
   including pinned upstream and UXP trees, all changes and generated inputs
   needed to rebuild, artwork, build configurations, patches, dependency and
   packaging recipes, tool versions and instructions. Include files outside
   Git that the build consumes. Verify a clean extraction and rebuild. Map
   every artifact to its source manifest and SHA-256. Check the final bytes
   after signing. GitHub's automatic source archive alone is insufficient.
5. Obtain explicit release authorization. Provide the matching source alongside
   binaries from first publication, with checksums, notices, release notes and
   a durable source link in the distribution. Preserve each published snapshot.
   Issue a new revision for changed bytes. Never silently replace release files.
   Hold publication on missing source, branding leaks, unresolved rights or
   failed security checks. Give the maintainer the exact evidence and next step.
