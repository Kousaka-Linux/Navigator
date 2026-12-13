# Kousaka Navigator prerelease compliance audit

Updated 2026-12-13

## Product identity and attribution

The first prerelease tester confirmed that the visible product name, icon, default Persona,
About artwork, and `KousakaNavigator` HTTP product token pass the WSLg branding
check. The desktop file, package name, launcher, executable basename, icon
installation path, and private library directory use Kousaka Navigator names.
The build now sets `MOZ_APP_BASENAME=KousakaNavigator` and
`MOZ_APP_VENDOR=Kousaka`, so new default profile/cache roots use Kousaka names.
The opaque upstream application GUID remains for extension compatibility; it
contains no Pale Moon mark and is not used as the product name. The packaged
`application.ini` values are `Name=Kousaka Navigator`,
`Vendor=Project Kousaka`, `UAName=KousakaNavigator`, and
`RemotingName=kousaka-navigator`. The executable also reports the Kousaka
identity at runtime.

About text and the package's build record identify Pale Moon and UXP as the
software basis. The source package preserves upstream copyright and license
files, `about:license`, and the source repositories' trademark notices. The
package recipe includes the complete LGPL-2.1 and CC BY-SA 3.0 texts for its
third-party artwork, plus GCC's GPL and runtime-exception texts.

The icon notice identifies Everaldo Coelho (YellowIcon), its Crystal Project
source on Wikimedia Commons, LGPL-2.1-or-later terms, and the orange recolor.
The bundled Persona notice identifies K-rey83, the exact AMO theme/version,
CC BY-SA 3.0, and the adapted frame image; the original XPI and full license
text are included.

The separate `about_box.jpg`/`about-background.png` artwork appears to depict
Ore no Imouto character art and has no separate license record. The project
owner explicitly authorized inclusion in this prerelease. That authorization
is recorded here; the image is not represented as CC BY-SA or otherwise
licensed for reuse, and it is not covered by the Persona add-on's license.

## Goanna name in the user agent

The UA identifies the engine as `Goanna`, factually and separately from the
`KousakaNavigator` product token. UXP's `platform/TRADEMARK` says Goanna's
owners claim common-law trademark protection, though it is not registered.
The package includes that upstream notice and uses no Goanna logo or
Goanna product branding. This is an engine attribution in the UA, not a claim
of affiliation. The full notice is retained in the frozen source bundle.

## Installed package and embedded resources

The original kousaka4 package was extracted and inspected. Its desktop file, launcher,
package name, executable, and `/usr/lib/kousaka-navigator/` installation tree
use Kousaka names. The application resource archives are named
`kousaka-navigator.res`; they contain no `services/sync`, `weave/sync`, or
`about:palemoon` paths. The first-run bookmark resource contains Kousaka
project/release links; the user confirmed them in a fresh profile. A
connection-error page was also checked and names Kousaka Navigator.

The archive retains upstream internal preference filenames such as
`defaults/preferences/palemoon.js` and `palemoon-branding.js`, plus historical
Pale Moon add-on identifiers in the inherited blocklist. These are embedded
implementation data, not application names or visible controls. The About
dialog and license page identify Pale Moon and UXP factually as source
attribution; the package does not use them as product brands.

## Corresponding source

The first Precise archive omitted three newly named resources. Its Git
patches recorded deletion of the original files. The corrected source-r2
archive restores kousaka.xhtml, kousaka.dtd and duckduckgo-kousaka.xml.
All three matched the published Precise DEB. Keep the original release
history and point users to the corrected archive.

For Jessie, export the exact Pale Moon and UXP pins, both working-tree
diffs, the three renamed files and the theme image. Fail on unexpected
untracked files. Verify the recovered resources against the installed
browser archives and search directory. The dedicated source asset includes
the compiler and assembler sources, build scripts, branding inputs and
per-file hashes. SOURCE-MANIFEST.txt identifies the corresponding DEB by
SHA-256. The two supplemental Git patches alone are incomplete.

## Upstream services

The build has automatic Pale Moon updater checks disabled. It still contains
Pale Moon-hosted add-on discovery/update and blocklist endpoints in the
upstream code. Sync is disabled at configure time and excluded from the
installed browser. The branding script removes inherited Sync preferences
from generated defaults. The package contains no Sync client, interface, or
Sync endpoint configuration.

Pale Moon Sync's Terms of Service explicitly disallow accessing its service
from a third-party client unless specifically allowed in writing, and say
systematic use by other desktop clients needs prior express written permission.
Kousaka Navigator would be such a client if it used that service. The build
uses `--disable-sync`, which compiles Sync out and removes its preferences UI,
commands, resources, and service implementation from the product. Sync is not
a dormant or disabled Navigator feature. The pinned upstream source archive
necessarily retains the upstream source tree, while its included mozconfig
records that Sync is not built. The archived Sync ToS and
redistribution terms snapshots downloaded on 2026-12-08 are in `compliance/`,
with SHA-256 sidecars. This restriction concerns using the upstream service,
not the right to redistribute the MPL-covered source.

The remaining Pale Moon add-on and blocklist service endpoints are documented
upstream dependencies. The terms reviewed for this audit do not state the same
third-party-client prohibition for those endpoints. Their continued use is
identified as upstream service use; it should not be presented as a Kousaka
service or as evidence of project affiliation.

## Archived terms

The current [Pale Moon redistribution terms](https://www.palemoon.org/redist.shtml)
were saved verbatim as HTML on 2026-12-08; the page itself says it was last
updated 19 May 2026. The archived file's SHA-256 is recorded alongside it.
The Sync terms were also saved because they contain the direct restriction
above. The HTML snapshots are included for reproducible review, not as
substitutes for the live policy or legal advice.

## Release disposition

The Jessie revision continues the independently branded Linux prerelease.
The existing About artwork is included under the project owner's
authorization for this prerelease. No separate reuse license is asserted.
The package maintainer contact is Project Kousaka (kousaka@kozume.moe).
Sync and automatic browser updates remain disabled at build time.
See [release readiness](RELEASE-READINESS.md) for the scope of testing.
