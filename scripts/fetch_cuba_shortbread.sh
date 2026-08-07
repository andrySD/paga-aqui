#!/usr/bin/env bash
# Fetch BBBike Shortbread vector MBTiles for Cuba into assets/maps/cuba.mbtiles
# See scripts/offline_cuba_basemap.md
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BUILD="$ROOT/scripts/.build"
mkdir -p "$BUILD" "$ROOT/assets/maps"

ZIP_URL="${ZIP_URL:-https://data.bbbike.org/osm/mbtiles/region/central-america/cuba/cuba.osm.mbtiles-shortbread.zip}"

echo "==> Download Shortbread Cuba MBTiles"
curl -L --fail -o "$BUILD/cuba-shortbread.zip" "$ZIP_URL"

echo "==> Unzip"
rm -rf "$BUILD/shortbread-out"
unzip -o "$BUILD/cuba-shortbread.zip" -d "$BUILD/shortbread-out"

MB="$(find "$BUILD/shortbread-out" -name '*.mbtiles' | head -1)"
if [[ -z "$MB" ]]; then
  echo "No .mbtiles found in archive" >&2
  exit 1
fi

cp "$MB" "$ROOT/assets/maps/cuba.mbtiles"
ls -lh "$ROOT/assets/maps/cuba.mbtiles"
echo "Done. Bump CubaBasemap.assetVersion in lib/features/map/data/cuba_basemap.dart before shipping."
echo "Ensure Git LFS tracks assets/maps/*.mbtiles (git lfs track 'assets/maps/*.mbtiles')."
