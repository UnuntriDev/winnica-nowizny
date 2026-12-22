#!/bin/sh
# Builds a theme package for shared hosting. The server has no Node or Composer,
# so vendor and assets/dist are built here and uploaded with the theme.
#
# Run from the repository root:
#   sh setup/build-release.sh
#
# Output: dist/winnica-nowizny-YYYYMMDD-HHMM.zip

set -eu

THEME_DIR="wp-theme/winnica-nowizny"
OUT_DIR="dist"
STAMP="$(date +%Y%m%d-%H%M)"
NAME="winnica-nowizny"
STAGE="$OUT_DIR/$NAME"
ARCHIVE="$OUT_DIR/$NAME-$STAMP.zip"

[ -d "$THEME_DIR" ] || { echo "Run this from the repository root" >&2; exit 1; }

echo "==> PHP dependencies"
# Use a local Composer if there is one, otherwise the Docker image.
if command -v composer >/dev/null 2>&1; then
  ( cd "$THEME_DIR" && composer install --no-dev --optimize-autoloader --quiet )
elif command -v docker >/dev/null 2>&1; then
  # Stops Git Bash on Windows from rewriting /app into a Windows path.
  MSYS_NO_PATHCONV=1 docker run --rm -v "$(pwd)/$THEME_DIR:/app" -w /app composer:2.8 \
    install --no-dev --optimize-autoloader --quiet
else
  echo "Composer or Docker is required" >&2
  exit 1
fi

echo "==> Frontend"
( cd "$THEME_DIR" && npm ci --silent && npm run build )

# The theme refuses to start without these, so check before packing.
[ -f "$THEME_DIR/assets/dist/.vite/manifest.json" ] || { echo "Vite manifest is missing, the build failed" >&2; exit 1; }
[ -f "$THEME_DIR/vendor/autoload.php" ] || { echo "vendor/autoload.php is missing" >&2; exit 1; }

echo "==> Copying files"
rm -rf "$STAGE"
mkdir -p "$STAGE"

# Only what the theme needs at runtime.
for item in \
  404.php acf-json assets functions.php front-page.php inc index.php \
  page.php screenshot.jpg style.css templates vendor
do
  [ -e "$THEME_DIR/$item" ] || { echo "$item is missing" >&2; exit 1; }
  cp -R "$THEME_DIR/$item" "$STAGE/"
done

# The built fonts are in assets/dist. Images stay: templates use them as defaults.
rm -rf "$STAGE/assets/fonts"

echo "==> Packing"
rm -f "$ARCHIVE"
# Git Bash on Windows has no zip, so PowerShell does it there.
if command -v zip >/dev/null 2>&1; then
  ( cd "$OUT_DIR" && zip -qr "$(basename "$ARCHIVE")" "$NAME" )
elif command -v powershell >/dev/null 2>&1; then
  # Not Compress-Archive: see setup/zip-dir.ps1.
  powershell -NoProfile -ExecutionPolicy Bypass -File "setup/zip-dir.ps1" \
    -SourceDir "$STAGE" -DestinationZip "$ARCHIVE"
else
  echo "zip or PowerShell is required" >&2
  exit 1
fi
rm -rf "$STAGE"

echo
echo "Package: $ARCHIVE"
du -sh "$ARCHIVE"
echo
echo "Upload its contents to wp-content/themes/winnica-nowizny"
echo "Do not upload plugins/timber-library: it conflicts with Timber in vendor/"
