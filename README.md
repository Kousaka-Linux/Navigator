# 🌐 Kousaka Navigator

*Best experienced with an unreasonable affection for the old internet.*

**Welcome to the World Wide Web! Again.**

It's 2026. Netscape is dead, GTK2 is supposedly obsolete, and Debian Jessie has been enjoying a quiet retirement for years.

Unfortunately, nobody asked Kirino.

Kousaka Navigator is an independently maintained browser based on Pale Moon and the Unified XUL Platform (UXP), bringing contemporary web browsing to Debian 8 Jessie and Kousaka Linux (kirino).

Yes, Debian 8. The one from 2015.

No, that isn't a typo.

And no, we aren't upgrading your entire operating system just to render a webpage.

## ☆ Why does this exist?

Remember when browsers had personality?

When toolbars were customizable, themes were more than three slightly different shades of grey, and installing a web browser didn't feel like installing another operating system?

We remember.

Kousaka Navigator exists because we like classic desktops, old computers, anime, and software that doesn't arbitrarily decide our hardware is too old.

Getting here involved compiler toolchains, dependency archaeology, several arguments with an assembler, and a particularly stubborn refusal to replace glibc.

Was this necessary?

Probably not.

Was it worth it?

Absolutely.

## ☆ Get Navigator

Download the amd64 DEB from the [Jessie prerelease](https://github.com/Kousaka-Linux/Navigator/releases/tag/v35.1.0-pre2).
Save SHA256SUMS alongside it. In that directory, verify the downloaded
files and install with Jessie’s dpkg.

```sh
grep '  kousaka-navigator_35.1.0.kousaka5+jessie2_amd64.deb$' SHA256SUMS | sha256sum -c - &&
sudo dpkg -i kousaka-navigator_35.1.0.kousaka5+jessie2_amd64.deb
kousaka-navigator
```

Check that the DEB itself reports `OK` before installing. The package uses
the system GTK2 theme and private C++ runtime libraries. Browser updates
are manual. See the [release notes](apps/navigator/RELEASE-NOTES-35.1.0-pre2.md)
for test coverage, known limitations and the hardware checklist.

## ☆ Features

- Native GTK2 interface.
- Maintained Goanna browser engine.
- Classic XUL extension architecture.
- Lightweight Personas, featuring Kirino and Ayase by default.
- Authentic Crystal icon artwork, now with more orange!
- Contemporary HTTPS support through NSS.
- Debian Jessie amd64, glibc 2.19 and native GTK2 on MATE.
- Modern C++ runtime without replacing system libraries.
- SSE2 support, because your processor doesn't need AVX to deserve love.
- Native Debian packaging.
- No Electron. You're welcome.

### Bonus feature: Netscape compatibility, apparently?

Several contemporary browser identification services recognize Kousaka Navigator as Netscape Navigator.

One even identified it as **Netscape 35.1.0**.

We could change our User-Agent product name to prevent this.

We have elected not to.

Somewhere, a very confused browser detection library is keeping the spirit of Netscape alive.

## ☆ System requirements

| Platform | Status |
|---|---|
| Debian 8 Jessie / Kousaka Linux (kirino) | amd64 prerelease |
| CPU | x86-64 with SSE2 |
| Desktop | GTK 2.24, tested with MATE |
| i386 | Experimental work only. No release package |
| Physical hardware | Earlier Jessie build passed the Dell smoke test. Retest this revision |
| An appreciation for Oreimo | Highly recommended |

You do not need a contemporary Linux distribution, a modern desktop environment, or a graphics card capable of rendering individual atoms.

The objective is to keep otherwise functional computers useful.

## ☆ Does the modern web work?

Our first Linux build visited all of these sites. Website compatibility can change between breakfast and lunch.

- DuckDuckGo
- Bluesky
- YouTube
- GitHub
- Various browser identification and fingerprint testing websites

The Dell Dimension C521 test box has an Athlon 64 X2 5600+, 4 GB of RAM and
a Radeon HD 7470. Navigator ran on it under Jessie. During earlier testing
on the same machine, YouTube played VP9 up to 720p before
the CPU began to struggle. The controls worked. JavaScript was still slow.

Then again, YouTube has a remarkable ability to make modern computers feel obsolete, too.

Website compatibility is not universal, and improvements remain ongoing.

## ☆ The technical stuff

For those who came for the engineering rather than the anime:

- Pale Moon / Unified XUL Platform
- GTK 2.24
- GCC 11.5 cross-toolchain
- Private libstdc++ and libgcc runtime
- glibc 2.19 target
- Yasm 1.3.0
- Isolated Debian Jessie sysroot

This prerelease uses pinned Pale Moon 35.1.0 and UXP sources. The [build guide](apps/navigator/SOURCE-BUILDING.md) explains how to get the exact source for a binary.

We modernize the application, not the entire operating system.

## ☆ Frequently asked questions

**Why GTK2?**

Because we like GTK2.

**Why Jessie?**

Jessie gives Kousaka Linux its Debian base, MATE gives us the desktop
we wanted, and GTK2 still looks right at home. Besides, somebody had
to explain to Jessie why Kirino is on the toolbar.

**What happened to the pangolin?**

Our first prerelease targeted Ubuntu 12.04. We preserved its
[Precise release and corrected source](https://github.com/Kousaka-Linux/Navigator/releases/tag/v35.1.0-pre1).
The current package targets Jessie and requires glibc 2.19.

**Why Kirino?**

Look at the name of the project.

**Is this Netscape?**

According to several websites, apparently.

**Is this an official Pale Moon release?**

No. Kousaka Navigator is independently maintained and independently branded.

**Is my vintage operating system magically secure now?**

No. Navigator is a browser, not a miracle worker.

Upstream updates and security improvements are incorporated on a best-effort basis.

**Can I remove the anime theme?**

Technically, yes.

Kirino will remember this.

## ☆ Source code and releases

Every publicly distributed binary release will include a corresponding source bundle containing the relevant upstream source, pinned UXP revision, project modifications, and build configuration.

You shouldn't need to excavate ancient Git commits to discover what source code produced your browser.

Applicable licenses, copyright notices, and upstream attribution are preserved.

## ☆ Credits

Kousaka Navigator would not exist without the work of:

- [Pale Moon](https://www.palemoon.org/)
- [Unified XUL Platform](https://repo.palemoon.org/MoonchildProductions/UXP)
- GTK
- Mozilla NSS
- GNU Compiler Collection
- The countless developers who made the classic Linux desktop possible.

Kousaka Navigator is an independent project and is not affiliated with or endorsed by the Pale Moon project.

Please direct issues concerning our builds, packaging, and modifications to this repository.

### Artwork

Original Crystal icon artwork by Everaldo Coelho (YellowIcon), licensed under the LGPL, via Wikimedia Commons.

Modified to be more orange.

Because orange is important.

The bundled lightweight theme is adapted from a community-created Firefox theme licensed under CC BY-SA 3.0. Original creator attribution, source information, and applicable licensing are retained alongside the theme assets.

## ☆ Licensing

Kousaka Navigator incorporates code licensed under the Mozilla Public License 2.0 and other applicable open-source licenses.

Individual components, artwork, and theme assets retain their respective licenses. See the accompanying licensing documentation and corresponding source bundles for details.

---

**Made with free software, stubbornness, and entirely too much Oreimo.**

*It's not like we backported an entire browser for you or anything, baka!*

🧡 Happy browsing! 🧡

*This website is best viewed in Kousaka Navigator.*
