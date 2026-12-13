# Kousaka Navigator branding milestone

Updated 2026-12-13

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
- Debian 8 Jessie amd64, GTK2, glibc 2.19 and SSE2. The original Ubuntu
  Precise release remains available separately.
- Jessie configures the explicit product token and writes UAName after
  applying the display name. Check the final application.ini and actual
  HTTP headers in both native and Firefox-compatible modes.
- The earlier WSLg visual review covered the icon, title, About artwork,
  error pages, new tab page, theme and fresh bookmarks. Existing profiles
  retain earlier bookmarks. Retest these on each new target.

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
   product token. Verify that upgrading Navigator preserves its own existing
   profile without taking over any upstream browser profile.
6. Recheck ordinary browsing, HTTPS certificates, video playback, and two-tab
   operation with the branded package.

