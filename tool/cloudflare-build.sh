#!/usr/bin/env bash
# Builds the site on Cloudflare (the Worker's build command runs this).
# Cloudflare's build machines don't come with Flutter, so this fetches it,
# updates the sitemap so it always lists every song and piece of writing,
# then builds the site into build/web, which wrangler.jsonc deploys.
set -euo pipefail

if [ ! -x /tmp/flutter/bin/flutter ]; then
  git clone --depth 1 -b stable https://github.com/flutter/flutter.git /tmp/flutter
fi
export PATH="/tmp/flutter/bin:$PATH"

flutter pub get
dart run tool/sitemap.dart
flutter build web --release
