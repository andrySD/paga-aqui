#!/usr/bin/env bash
# Rebuild assets/maps/cuba.mbtiles from Geofabrik Cuba OSM extract.
# See scripts/build_cuba_basemap.md
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BUILD="$ROOT/scripts/.build"
mkdir -p "$BUILD" "$ROOT/assets/maps"

PBF_URL="${PBF_URL:-https://download.geofabrik.de/central-america/cuba-latest.osm.pbf}"
COUNTRIES_URL="${COUNTRIES_URL:-https://raw.githubusercontent.com/datasets/geo-countries/master/data/countries.geojson}"

if ! command -v osmium >/dev/null; then
  echo "osmium-tool is required (brew install osmium-tool)" >&2
  exit 1
fi

echo "==> Download Cuba OSM extract"
curl -L --fail -o "$BUILD/cuba-latest.osm.pbf" "$PBF_URL"

echo "==> Filter highways / places / coast / rivers"
osmium tags-filter "$BUILD/cuba-latest.osm.pbf" \
  w/highway \
  n/place=city,town,village,hamlet,suburb \
  w/natural=coastline \
  w/waterway=river,canal \
  r/place=city,town \
  -o "$BUILD/cuba-map.osm.pbf" -O

echo "==> Export GeoJSON"
osmium export "$BUILD/cuba-map.osm.pbf" -o "$BUILD/cuba-map.geojson" -O

echo "==> Cuba land polygon"
curl -L --fail -o "$BUILD/countries.geojson" "$COUNTRIES_URL"
python3 - <<PY
import json
from pathlib import Path
build = Path("$BUILD")
data = json.loads((build / "countries.geojson").read_text())
cuba = None
for f in data["features"]:
    props = f.get("properties") or {}
    name = (props.get("ADMIN") or props.get("name") or props.get("NAME") or "").lower()
    iso = (
        props.get("ISO_A2")
        or props.get("iso_a2")
        or props.get("ISO3166-1-Alpha-2")
        or ""
    ).upper()
    if iso == "CU" or name == "cuba":
        cuba = f
        break
if cuba is None:
    raise SystemExit("Cuba feature not found in countries.geojson")
(build / "cuba-land.geojson").write_text(
    json.dumps({"type": "FeatureCollection", "features": [cuba]})
)
print("wrote", build / "cuba-land.geojson")
PY

echo "==> Rasterize MBTiles (z5–z12)"
python3 "$ROOT/scripts/build_cuba_basemap.py" \
  --geojson "$BUILD/cuba-map.geojson" \
  --land "$BUILD/cuba-land.geojson" \
  --output "$ROOT/assets/maps/cuba.mbtiles"

ls -lh "$ROOT/assets/maps/cuba.mbtiles"
echo "Done. Bump CubaBasemap.assetVersion in lib/features/map/data/cuba_basemap.dart if shipping an update."
