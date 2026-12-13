#!/usr/bin/env python3
"""Compare the installed browser payload with the exported application tree."""
import sys
from pathlib import Path
import brotli
sys.dont_write_bytecode = True

pm, installed = map(Path, sys.argv[1:])
sys.path.insert(0, str(pm / 'platform/python/mozbuild'))
from mozpack.mozjar import JarReader, Brotli
Brotli.decompress = staticmethod(brotli.decompress)

browser = installed / 'browser'
jar = JarReader(file=str(browser/'kousaka-navigator.res'))
for resource, source in [
    ('chrome/browser/content/browser/kousaka.xhtml', 'base/content/kousaka.xhtml'),
    ('chrome/en-US/locale/browser/kousaka.dtd', 'locales/en-US/chrome/browser/kousaka.dtd'),
    ('chrome/browser/skin/classic/browser/kousaka-theme-frame.jpg', 'themes/linux/kousaka-theme-frame.jpg'),
]:
    if jar[resource.encode()].read() != (pm/'palemoon'/source).read_bytes():
        sys.exit('resource mismatch: '+source)
    print('Matched', source)
bookmarks = jar[b'defaults/profile/bookmarks.html'].read()
project = b'https://github.com/Kousaka-Linux/Navigator'
if project + b'/releases' not in bookmarks or b'palemoon.org' in bookmarks.lower():
    sys.exit('unexpected first-run bookmarks')
if jar[b'chrome/browser/content/branding/about-background.png'].read() != (
        pm/'palemoon/branding/unofficial/content/about-background.png').read_bytes():
    sys.exit('About artwork mismatch')
print('Checked first-run bookmarks and About artwork')
search = 'searchplugins/duckduckgo-kousaka.xml'
if (browser/search).read_bytes() != (pm/'palemoon/locales/en-US'/search).read_bytes():
    sys.exit('search definition mismatch')
print('Matched', search)
for archive in (jar, JarReader(file=str(installed/'kousaka-navigator.res'))):
    for path in archive.entries:
        if any(pattern in path.lower() for pattern in (b'services/sync', b'weave/sync', b'/palemoon.xhtml')):
            sys.exit('unexpected resource: '+repr(path))
for line in ['Name=Kousaka Navigator','Vendor=Project Kousaka','UAName=KousakaNavigator','RemotingName=kousaka-navigator']:
    if line not in (installed/'application.ini').read_text().splitlines():
        sys.exit('identity mismatch: '+line)
print('Checked product identity and absence of Sync resources')
