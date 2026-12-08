# 🌐 Kousaka Navigator

**Reports of the classic desktop's death have been greatly exaggerated.**

It's 2026. Your computer still works. Your favorite Linux distribution still boots. Unfortunately, the software industry has collectively decided that neither of those things matters.

We disagree.

Kousaka Navigator is an independently maintained, GTK2-based web browser derived from Pale Moon and the Unified XUL Platform (UXP), bringing contemporary browser technology to operating systems that everyone else has apparently forgotten about.

Starting with Ubuntu 12.04 Precise Pangolin.

Yes, that Ubuntu 12.04.

## Why does this exist?

Because we like old computers.

Because GTK2 was perfectly fine.

Because browsing the internet shouldn't require replacing an otherwise functional operating system.

And because telling us something is obsolete is a remarkably effective way of getting us to spend an evening proving otherwise.

Rather than dusting off an ancient browser and hoping the modern web still works, Kousaka Navigator takes maintained upstream browser code and brings it back to legacy Linux userspace.

It took a custom compiler toolchain, some dependency archaeology, and a rather stubborn refusal to upgrade glibc.

But here we are.

## What's under the hood?

- Maintained UXP browser engine.
- Native GTK2 interface that actually respects your desktop theme.
- Ubuntu 12.04 and glibc 2.15 compatibility.
- Modern NSS cryptography and HTTPS support.
- GCC 11.5 cross-compilation infrastructure.
- Private modern C++ runtime libraries.
- SSE2 compatibility, because not everything needs AVX.
- Native Debian packaging.
- Authentic Crystal icon artwork, with a little extra orange.

No Electron. No mandatory desktop environment upgrade. No replacing half your operating system just to open a web page.

## Does it actually work?

Yes! The initial amd64 build has successfully browsed:

- DuckDuckGo
- Bluesky
- YouTube
- Browser fingerprint testing services

YouTube was somewhat sluggish during WSLg testing. In fairness, YouTube has a remarkable talent for making even contemporary computers question their life choices.

| Platform | Status |
|---|---|
| Ubuntu 12.04 amd64 userspace | Working |
| Ubuntu 12.04 i386 | Under development |
| Physical legacy hardware | Testing pending |

The pangolin lives. 🐧

## What this project is not

Kousaka Navigator is not an official Pale Moon build, a comprehensive operating system security solution, or a promise that every website on Earth will behave itself.

Running an old operating system comes with limitations. We aim to improve what we reasonably can without pretending those limitations don't exist.

Upstream updates and compatibility improvements are maintained on a best-effort basis.

## A little housekeeping

Every publicly distributed binary release will be accompanied by a frozen corresponding source bundle, including the relevant upstream source, pinned UXP revision, project modifications, and build configuration.

You shouldn't need a degree in Git archaeology to find the source code corresponding to your installed browser.

Applicable licenses, copyright notices, and upstream attribution are preserved.

## Credits

Kousaka Navigator stands on the shoulders of some rather substantial open-source projects:

- [Pale Moon](https://www.palemoon.org/)
- [Unified XUL Platform](https://repo.palemoon.org/MoonchildProductions/UXP)
- GTK
- Mozilla NSS
- GNU Compiler Collection

Kousaka Navigator is independently maintained and is not affiliated with or endorsed by the Pale Moon project.

Please direct issues concerning our builds, packaging, and compatibility modifications to this repository.

### Artwork

Original Crystal icon artwork by Everaldo Coelho (YellowIcon), licensed under the LGPL, via Wikimedia Commons.

Modified by the Kousaka project to be considerably more orange.

Because orange is important.

## Licensing

Kousaka Navigator incorporates code licensed under the Mozilla Public License 2.0 and other applicable open-source licenses. Individual components and artwork retain their respective licenses.

See the accompanying license documentation and corresponding source bundles for details.

---

*Made with open-source software, questionable amounts of determination, and an unreasonable affection for obsolete operating systems.*

**Welcome back to the World Wide Web. 🧡**
