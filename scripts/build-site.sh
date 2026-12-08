#!/usr/bin/env bash
# Builds the whole website into dist/:
#   /            hub page listing every app        (landing/index.html)
#   /buildback/  BuildBack's landing page          (landing/buildback/)
#   /app/        the BuildBack web app             (Expo export)
set -euo pipefail
cd "$(dirname "$0")/.."
OUT="${1:-dist}"
rm -rf "$OUT"
npx expo export --platform web --output-dir "$OUT/app"
cp -R landing/. "$OUT/"
echo "Site built in $OUT"
