# Kousaka Navigator branding milestone

Updated: 2026-12-08

## Product identity

- Product name: Kousaka Navigator.
- Vendor and support links: `https://github.com/Kousaka-Linux/Navigator`.
- HTTP product token: `KousakaNavigator`, set explicitly at configure time
  through `MOZ_APP_UA_NAME` and in `application.ini`. Pale Moon's per-site
  UA templates also use this product token.
- `application.ini`, the desktop entry, launcher, icon, About page, error
  messages, and HTTP product token identify Kousaka Navigator. The opaque
  upstream application GUID remains for extension compatibility.
- Pale Moon Sync is compiled out entirely. First-run bookmark links and
  product-facing vendor, help, feedback, and release-note links point to the
  Kousaka Navigator repository.

## Artwork and licensing

- Browser icon source: `branding/assets/Crystal_Project_browser.png`,
  Crystal Project by Everaldo Coelho (YellowIcon), from Wikimedia Commons,
  LGPL-2.1-or-later. The derivative hue-shifts the original to orange and
  retains its transparency and shading. Original image, license text, and
  attribution are included in the package documentation.
- Default lightweight theme source: local `kousaka.xpi`, “ore no imouto -
  Kirino & Ayase” version 2.0, credited by AMO to K-rey83 and listed as
  CC BY-SA 3.0. Its banner and color palette are adapted into Pale Moon's
  existing lightweight-theme system. The original XPI, extracted banner, and
  attribution/license links are included in the package documentation.
- The Firefox WebExtension XPI itself is not installed.
- About dialog background: supplied `about_box.jpg` (700x410), converted to
  PNG as required by the existing skin slot. Both source and converted files
  are retained in package documentation.
- Reapplication is scripted in `scripts/apply-branding.sh` and is
  invoked by the Pale Moon build and package scripts.

## Build and package

- Pale Moon source commit: `2ff220f69771d9b2c00262119473602387469b0b`.
- UXP source commit: `719b9d6dcde5eb89416e98e59c66d107b44d11c6`.
- Built for Ubuntu 12.04 Precise amd64, GTK2, and an SSE2 baseline using the
  isolated GCC 11.5.0 toolchain and Precise sysroot.
- Browser build completed successfully with zero compiler warnings.
- Native package: `release/kousaka-navigator_35.1.0~kousaka4+precise1_amd64.deb`.
- SHA-256: `b84550cd9f78c4e19ac0631ade566d162041f8c9b817edea09d871362910ad6b`.
- Package metadata and contents were inspected; the package includes the
  branded launcher, icon, original icon and theme sources, license notices,
  and the generated browser resource archive. The package checksum verifies.
- WSLg checks confirmed the product name, window title, About art, default
  theme, UA, new-tab page, About page, and rebranded connection-error page.
  A fresh profile shows Kousaka project/release bookmarks and generic browser
  folders. Existing profiles retain their earlier bookmarks by design.
  YouTube playback worked, though JavaScript-heavy YouTube pages were slow.
  Stock Precise hardware has not been tested.
- i386 browser packaging remains outstanding. No external publication has
  occurred. The independent-derivative licensing and branding assessment is
  documented in [the compliance audit](COMPLIANCE-AUDIT.md) and
  [release readiness](RELEASE-READINESS.md).

## Manual test checklist

1. Install the package on a real Ubuntu 12.04 amd64 system and launch it from
   the Applications menu and from the `kousaka-navigator` command.
2. Confirm the orange Crystal Project icon and “Kousaka Navigator” naming in
   the menu, window, and about dialog. Check the about dialog's Pale Moon/UXP
   attribution and Kousaka project link, and confirm the supplied About
   background appears.
3. On a fresh profile, check that the Ore no Imouto banner appears in the
   browser chrome, the selected/unselected tab text is readable, and toolbar
   controls remain usable with the system GTK2 theme. Confirm that selecting
   another lightweight theme still works.
4. Open a new tab and a fresh profile; verify the welcome flow, Kousaka
   project/release bookmarks, and vendor/support links use the Navigator
   repository. Existing profile bookmarks are preserved.
5. Confirm the HTTP User-Agent contains the truthful `KousakaNavigator`
   product token. Also check that the profile directory remains the same one
   used by the earlier Pale Moon test build.
6. Recheck ordinary browsing, HTTPS certificates, video playback, and two-tab
   operation with the branded package.

