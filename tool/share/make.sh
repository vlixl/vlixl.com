#!/usr/bin/env bash
# Rebuilds web/share.jpg, the image shown when a vlixl.com link is shared.
#
# Edit the layout or text in tool/share/share.svg, then run from the project
# root:
#
#   bash tool/share/make.sh
#
# Needs Inkscape, Python with Pillow, and the Outfit font installed
# (https://fonts.google.com/specimen/Outfit).
set -euo pipefail
cd "$(dirname "$0")/../.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# Inkscape can't read .webp, so hand it a PNG copy of the portrait.
python3 -c "from PIL import Image; Image.open('assets/images/portrait.webp').convert('RGB').save('$tmp/portrait.png')"
sed -e "s|__PORTRAIT__|file://$tmp/portrait.png|" \
    -e "s|__LOGO__|file://$PWD/assets/logo.svg|" \
    tool/share/share.svg > "$tmp/share.svg"
inkscape "$tmp/share.svg" --export-type=png --export-filename="$tmp/share.png" \
  --export-width=1200 2>/dev/null
python3 -c "from PIL import Image; Image.open('$tmp/share.png').convert('RGB').save('web/share.jpg', quality=88, optimize=True, progressive=True)"
echo "Wrote web/share.jpg"
