#!/usr/bin/env bash
# Vercel's build machines have no Flutter: fetch the SDK this app is built
# with (keep in step with the local one) into .flutter, then the packages.
set -euo pipefail

FLUTTER_VERSION=3.50.3

if [ ! -x .flutter/bin/flutter ]; then
  git clone --depth 1 --branch "$FLUTTER_VERSION" \
    https://github.com/flutter/flutter.git .flutter
fi
.flutter/bin/flutter config --no-analytics --enable-web >/dev/null
.flutter/bin/flutter pub get
