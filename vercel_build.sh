#!/usr/bin/env bash
set -euo pipefail

FLUTTER_DIR="${HOME:-/tmp}/flutter"

if ! command -v flutter >/dev/null 2>&1; then
  if [ ! -d "$FLUTTER_DIR" ]; then
    echo "Installing Flutter SDK (stable)..."
    git clone https://github.com/flutter/flutter.git --branch stable --depth 1 "$FLUTTER_DIR"
  fi
  export PATH="$FLUTTER_DIR/bin:$PATH"
  git config --global --add safe.directory "$FLUTTER_DIR" || true
fi

flutter --version
flutter config --enable-web --no-analytics
flutter pub get

if [ -n "${API_BASE_URL:-}" ]; then
  echo "Building Flutter Web with custom API_BASE_URL=$API_BASE_URL"
  flutter build web --release --dart-define="API_BASE_URL=${API_BASE_URL}"
else
  echo "Building Flutter Web with default production API URL"
  flutter build web --release
fi
