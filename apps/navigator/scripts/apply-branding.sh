#!/usr/bin/env bash
set -euo pipefail

APP_DIR="$(cd "$(dirname "$0")/.." && pwd)"
PM_DIR="${PM_DIR:-$APP_DIR/upstream/palemoon}"
BRAND="$PM_DIR/palemoon/branding/unofficial"
ASSETS="$APP_DIR/branding/assets"
THEME="$ASSETS/ore-no-imouto"
CONFVARS="$PM_DIR/palemoon/confvars.sh"

if [[ ! -d "$BRAND" || ! -f "$ASSETS/kousaka-navigator-orange.png" ]]; then
  echo "Pale Moon source or Navigator branding assets are missing" >&2
  exit 1
fi
sed -i \
  -e 's/^MOZ_APP_BASENAME=Palemoon[[:space:]]*$/MOZ_APP_BASENAME=KousakaNavigator/' \
  -e 's/^MOZ_APP_VENDOR=Moonchild$/MOZ_APP_VENDOR=Kousaka/' \
  -e 's/^OMNIJAR_NAME=palemoon\.res$/OMNIJAR_NAME=kousaka-navigator.res/' \
  "$CONFVARS"
install -m 0644 "$THEME/theme-frame.jpg" \
  "$PM_DIR/palemoon/themes/linux/kousaka-theme-frame.jpg"
install -m 0644 "$ASSETS/about-background.png" \
  "$BRAND/content/about-background.png"

install -m 0644 "$ASSETS/icons/16x16.png" "$BRAND/default16.png"
install -m 0644 "$ASSETS/icons/32x32.png" "$BRAND/default32.png"
install -m 0644 "$ASSETS/icons/48x48.png" "$BRAND/default48.png"
install -m 0644 "$ASSETS/icons/48x48.png" "$BRAND/content/icon48.png"
install -m 0644 "$ASSETS/icons/64x64.png" "$BRAND/content/icon64.png"
install -m 0644 "$ASSETS/icons/128x128.png" "$BRAND/mozicon128.png"
install -m 0644 "$ASSETS/icons/256x256.png" "$BRAND/content/about-logo.png"
install -m 0644 "$ASSETS/icons/512x512.png" "$BRAND/content/about-logo@2x.png"

python3 - "$BRAND" <<'PY'
from pathlib import Path
import sys
import re
brand = Path(sys.argv[1])
changes = {
    'configure.sh': [('New Moon', 'Kousaka Navigator')],
    'locales/en-US/brand.properties': [
        ('brandShortName=New Moon', 'brandShortName=Kousaka Navigator'),
        ('brandFullName=New Moon', 'brandFullName=Kousaka Navigator'),
        ('vendorShortName=Moonchild', 'vendorShortName=Project Kousaka')],
    'locales/en-US/brand.dtd': [
        ('"New Moon"', '"Kousaka Navigator"'),
        ('"a community developer"', '"Project Kousaka"')],
    'newmoon.desktop': [('New Moon', 'Kousaka Navigator')],
    'pref/palemoon-branding.js': [
        ('http://www.palemoon.org/', 'https://github.com/Kousaka-Linux/Navigator'),
        ('http://www.palemoon.org/unofficial.shtml', 'https://github.com/Kousaka-Linux/Navigator'),
        ('http://www.palemoon.org/releasenotes.shtml', 'https://github.com/Kousaka-Linux/Navigator/releases'),
        ('https://addons.palemoon.org/themes/', 'https://github.com/Kousaka-Linux/Navigator')],
}
for rel, pairs in changes.items():
    path = brand / rel
    text = path.read_text()
    for old, new in pairs:
        text = text.replace(old, new)
    path.write_text(text)

configure = brand / 'configure.sh'
text = configure.read_text()
if 'MOZ_APP_UA_NAME=' not in text:
    text = text.rstrip() + '\nMOZ_APP_UA_NAME="KousakaNavigator"\n'
    configure.write_text(text)
PY

UA_OVERRIDES="$PM_DIR/palemoon/branding/shared/pref/uaoverrides.inc"
sed -i 's/#define PM_SLICE PaleMoon\//#define PM_SLICE KousakaNavigator\//g' "$UA_OVERRIDES"

# Sync is not part of Navigator. The configure flag compiles it out; remove
# inherited Sync service preferences as well so none are shipped in defaults.
python3 - "$BRAND/pref/palemoon-branding.js" <<'PY'
from pathlib import Path
import sys
p = Path(sys.argv[1])
text = p.read_text()
text = '\n'.join(line for line in text.splitlines()
                 if 'sync' not in line.lower()) + '\n'
p.write_text(text)
PY

# Replace Pale Moon's binary redistribution notice with accurate derivative
# attribution and the applicable open-source licensing/source links.
cat > "$PM_DIR/palemoon/base/content/overrides/app-license.html" <<'HTML'
<p><b>Kousaka Navigator</b> is an independently built and branded browser
distributed by Project Kousaka. It is based on source code from Pale Moon and
UXP and is not an official Pale Moon binary.</p>
<p>Most of the source code is available under the Mozilla Public License 2.0;
other components are governed by their respective licenses listed below.
Corresponding source and build materials are available from the
<a href="https://github.com/Kousaka-Linux/Navigator/releases">Kousaka Navigator
release page</a>.</p>
HTML

python3 - "$PM_DIR/platform/toolkit/content/license.html" <<'PY'
from pathlib import Path
import sys
p = Path(sys.argv[1])
text = p.read_text()
text = text.replace('https://developer.palemoon.org/',
                    'https://github.com/Kousaka-Linux/Navigator/releases')
p.write_text(text)
PY

# Rebrand upstream strings that appear in browser error dialogs and settings.
python3 - "$PM_DIR/palemoon/locales/en-US/chrome/browser" \
  "$PM_DIR/palemoon/locales/en-US/chrome/overrides/appstrings.properties" \
  "$PM_DIR/platform/toolkit/locales/en-US/chrome/global/aboutRights.dtd" <<'PY'
from pathlib import Path
import sys
browser = Path(sys.argv[1])
for rel in (
    'statusbar/statusbar-overlay.dtd',
    'statusbar/statusbar-prefs.dtd',
    'preferences/tabs.dtd',
):
    path = browser / rel
    if path.exists():
        path.write_text(path.read_text().replace('Pale Moon', 'Kousaka Navigator'))
appstrings = Path(sys.argv[2])
appstrings.write_text(appstrings.read_text().replace('Pale Moon', 'Kousaka Navigator'))
rights = Path(sys.argv[3])
text = rights.read_text()
text = text.replace(
    'You are not granted any trademark rights or licenses to the trademarks of Moonchild Productions or any other party, including without limitation the Basilisk and Pale Moon names or logos.',
    'You are not granted any trademark rights or licenses to third-party names or logos.')
rights.write_text(text)
PY

# The upstream about:palemoon page is product branding, not source attribution.
# Give it a Kousaka route and neutral Kousaka title/credit in this derivative.
python3 - "$PM_DIR/palemoon" <<'PY'
from pathlib import Path
import sys
root = Path(sys.argv[1])
base = root / 'base'
locales = root / 'locales'
components = root / 'components'
for old, new in ((base / 'content/palemoon.xhtml', base / 'content/kousaka.xhtml'),
                 (locales / 'en-US/chrome/browser/palemoon.dtd',
                  locales / 'en-US/chrome/browser/kousaka.dtd')):
    if old.exists() and not new.exists():
        old.rename(new)

jar = base / 'jar.mn'
text = jar.read_text().replace('content/browser/palemoon.xhtml',
                               'content/browser/kousaka.xhtml')
text = text.replace('(content/palemoon.xhtml)', '(content/kousaka.xhtml)')
jar.write_text(text)
jar = locales / 'jar.mn'
text = jar.read_text().replace('locale/browser/palemoon.dtd',
                               'locale/browser/kousaka.dtd')
text = text.replace('(%chrome/browser/palemoon.dtd)',
                    '(%chrome/browser/kousaka.dtd)')
jar.write_text(text)

xhtml = base / 'content/kousaka.xhtml'
text = xhtml.read_text().replace('chrome://browser/locale/palemoon.dtd',
                                 'chrome://browser/locale/kousaka.dtd')
xhtml.write_text(text)

dtd = locales / 'en-US/chrome/browser/kousaka.dtd'
text = dtd.read_text()
text = text.replace('The Chronicles of the Pale Moon, 66:1',
                    'Kousaka Navigator')
text = text.replace('from <strong>The Chronicles of the Pale Moon,</strong> 66:1',
                    'Project Kousaka')
dtd.write_text(text)

redirector = components / 'nsAboutRedirector.js'
text = redirector.read_text().replace('"palemoon": {', '"kousaka": {')
text = text.replace('chrome://browser/content/palemoon.xhtml',
                    'chrome://browser/content/kousaka.xhtml')
redirector.write_text(text)
PY

# Keep the first-run bookmark set and search referral tags in Navigator's
# identity instead of retaining Pale Moon's product links or tracking token.
python3 - "$PM_DIR/palemoon/locales/generic/profile/bookmarks.html.in" \
  "$PM_DIR/palemoon/locales/en-US/searchplugins" <<'PY'
from pathlib import Path
import sys
bookmarks, search_dir = Path(sys.argv[1]), Path(sys.argv[2])
lines = [line for line in bookmarks.read_text().splitlines()
         if 'palemoon.org' not in line.lower() and '>Pale Moon<' not in line
         and 'github.com/Kousaka-Linux/Navigator' not in line]
insert = [
    '        <DT><A HREF="https://github.com/Kousaka-Linux/Navigator">Kousaka Navigator project</A>',
    '        <DT><A HREF="https://github.com/Kousaka-Linux/Navigator/releases">Kousaka Navigator releases</A>',
]
idx = next((i for i, line in enumerate(lines) if '</DL><p>' in line), len(lines))
lines[idx:idx] = insert
bookmarks.write_text('\n'.join(lines) + '\n')

for path in search_dir.glob('*.xml'):
    text = path.read_text()
    text = text.replace('value="palemoon"', 'value="kousakanavigator"')
    text = text.replace('ext=palemoon&amp;', 'ext=kousakanavigator&amp;')
    text = text.replace('rs=palemoon', 'rs=kousakanavigator')
    text = text.replace('client=palemoon&amp;', 'client=kousakanavigator&amp;')
    path.write_text(text)

old_search = search_dir / 'duckduckgo-palemoon.xml'
new_search = search_dir / 'duckduckgo-kousaka.xml'
if old_search.exists() and not new_search.exists():
    old_search.rename(new_search)
listing = search_dir / 'list.txt'
listing.write_text(listing.read_text().replace(
    'duckduckgo-palemoon', 'duckduckgo-kousaka'))
PY

python3 - "$BRAND/pref/palemoon-branding.js" <<'PY'
from pathlib import Path
import re, sys
p = Path(sys.argv[1]); text = p.read_text()
links = {
    'startup.homepage_welcome_url': 'https://github.com/Kousaka-Linux/Navigator',
    'startup.homepage_override_url': 'https://github.com/Kousaka-Linux/Navigator',
    'app.releaseNotesURL': 'https://github.com/Kousaka-Linux/Navigator/releases',
}
for key, value in links.items():
    text = re.sub(r'(pref\("' + re.escape(key) + r'",\s*")[^"]*("\);)',
                  r'\g<1>' + value + r'\g<2>', text)
p.write_text(text)
PY

python3 - "$PM_DIR/palemoon/themes/linux/jar.mn" \
  "$PM_DIR/palemoon/themes/linux/browser.css" \
  "$PM_DIR/palemoon/app/profile/palemoon.js" \
  "$PM_DIR/palemoon/base/content/aboutDialog.xul" <<'PY'
from pathlib import Path
import json, sys
jar, css, prefs, about = map(Path, sys.argv[1:])
entry = '  skin/classic/browser/kousaka-theme-frame.jpg (kousaka-theme-frame.jpg)\n'
text = jar.read_text()
if 'kousaka-theme-frame.jpg' not in text:
    marker = '  skin/classic/browser/identity.png\n'
    if marker not in text:
        raise SystemExit('Could not find browser theme image insertion point')
    jar.write_text(text.replace(marker, marker + entry, 1))
text = css.read_text()
rule = '''\n/* Kousaka Navigator default lightweight theme artwork. */
#main-window[lwtheme] {
  background-position: right top;
  background-repeat: no-repeat;
}
'''
if 'Kousaka Navigator default lightweight theme artwork' not in text:
    css.write_text(text + rule)

data = {
  'id': 'kousaka-navigator-oreimo',
  'name': 'Kousaka Navigator - Ore no Imouto: Kirino & Ayase',
  'headerURL': 'chrome://browser/skin/kousaka-theme-frame.jpg',
  'accentcolor': '#82ede8',
  'textcolor': '#3d2c04',
  'author': 'K-rey83; adapted for Project Kousaka',
  'description': 'Ore no Imouto theme adapted as the Kousaka Navigator default.'
}
line = 'pref("lightweightThemes.usedThemes", ' + json.dumps(json.dumps([data])) + ');'
is_selected = 'pref("lightweightThemes.isThemeSelected", true);'
text = prefs.read_text()
if 'kousaka-navigator-oreimo' not in text:
    marker = 'pref("lightweightThemes.animation.enabled", false);'
    if marker not in text:
        raise SystemExit('Could not find lightweight theme default insertion point')
    text = text.replace(marker, marker + '\n' + line + '\n' + is_selected, 1)
    prefs.write_text(text)

text = about.read_text()
new_credit = '''        <description class="text-credits text-center">
          Kousaka Navigator is maintained by Project Kousaka and is based on
          <label class="text-link" href="https://repo.palemoon.org/MoonchildProductions/Pale-Moon">Pale Moon</label>
          and <label class="text-link" href="https://repo.palemoon.org/MoonchildProductions/UXP">UXP</label>.
          Visit the <label class="text-link" href="https://github.com/Kousaka-Linux/Navigator">Kousaka Navigator project</label>
          for support and project information.
        </description>'''
if 'Kousaka Navigator is maintained by Project Kousaka' not in text:
    start = text.index('        <description class="text-credits text-center">\n#if defined(MOZ_OFFICIAL_BRANDING)')
    end = text.index('        </description>    ', start) + len('        </description>')
    about.write_text(text[:start] + new_credit + text[end:])
PY

python3 - "$PM_DIR/palemoon/app/profile/palemoon.js" <<'PY'
from pathlib import Path
import sys
p = Path(sys.argv[1]); text = p.read_text()
text = text.replace('pref("browser.feedback.url", "https://forum.palemoon.org");',
                    'pref("browser.feedback.url", "https://github.com/Kousaka-Linux/Navigator/issues");')
text = text.replace('pref("browser.slowstartup.help.url", "http://www.palemoon.org/support/slowstartup.shtml");',
                    'pref("browser.slowstartup.help.url", "https://github.com/Kousaka-Linux/Navigator");')
text = text.replace('pref("app.support.baseURL", "http://www.palemoon.org/support/");',
                    'pref("app.support.baseURL", "https://github.com/Kousaka-Linux/Navigator");')
p.write_text(text)
PY

SHARED_PREF="$PM_DIR/palemoon/branding/shared/pref/preferences.inc"
sed -i \
  -e 's#https://www.palemoon.org/firstrun.shtml#https://github.com/Kousaka-Linux/Navigator#g' \
  -e 's#https://www.palemoon.org/#https://github.com/Kousaka-Linux/Navigator#g' \
  -e 's#https://addons.palemoon.org/themes/#https://github.com/Kousaka-Linux/Navigator#g' \
  "$SHARED_PREF"

# Preserve the existing profile identity (Name/Vendor) while giving HTTP a
# truthful, distinct product token and matching visible CodeName.
APPINI="$PM_DIR/palemoon/app/application.ini"
sed -i \
  -e 's/^Vendor=Moonchild Productions$/Vendor=Project Kousaka/' \
  -e 's/^Name=Pale Moon$/Name=Kousaka Navigator/' \
  -e 's/^RemotingName=@MOZ_APP_REMOTINGNAME@$/RemotingName=kousaka-navigator/' \
  "$APPINI"
if ! grep -q '^UAName=KousakaNavigator$' "$APPINI"; then
  sed -i '/^Name=Kousaka Navigator$/a UAName=KousakaNavigator' "$APPINI"
fi
echo "Applied Kousaka Navigator branding to $BRAND"
