# Offline Cuba basemap (Shortbread vector)

The app ships a **cropped Shortbread vector MBTiles** basemap of Cuba so the map
works without network. Online sync is for **places only** (see issue #20 for
local place cache).

## Spec (current)

| Item | Value |
|------|--------|
| Format | Vector MBTiles (gzip PBF / MVT), Shortbread schema |
| Source | [BBBike Cuba Shortbread](https://data.bbbike.org/osm/mbtiles/region/central-america/cuba/cuba.osm.mbtiles-shortbread.zip) |
| Crop | Cuba camera bounds `-85.0,19.7,-74.0,23.4` + **1 tile** margin per zoom |
| Style | VersaTiles **Neutrino** (`assets/maps/styles/neutrino.json`), source id `versatiles-shortbread` |
| Zoom | Native **0–14** in the archive; UI overzoom to **18**; camera `minZoom` **5** |
| Initial view | `CameraFit.bounds` with `minZoom: 6.2` (portrait otherwise ~z5.5) |
| License | © OpenStreetMap contributors ([ODbL](https://www.openstreetmap.org/copyright)); extract via BBBike |
| Install size | **~80 MB** after crop (`124911` tiles; measure after each fetch) |
| Runtime | Asset copied once to app support dir; `mbtiles` + `MbtilesVectorTileProvider` + `vector_map_tiles` 9-beta |

Basemap updates ship with **app releases**. After replacing the asset, bump
`CubaBasemap.assetVersion` in
[`lib/features/map/data/cuba_basemap.dart`](../lib/features/map/data/cuba_basemap.dart)
(currently **`5`** = cropped Shortbread).

## Fetch / update

```bash
chmod +x scripts/fetch_cuba_shortbread.sh
./scripts/fetch_cuba_shortbread.sh
```

Pipeline:

1. Download BBBike zip → `scripts/.build/cuba-shortbread.zip`
2. Unzip → keep raw copy at `scripts/.build/cuba-shortbread-raw.mbtiles`
3. Crop + validate → `assets/maps/cuba.mbtiles` via
   [`scripts/crop_cuba_shortbread_mbtiles.py`](crop_cuba_shortbread_mbtiles.py)

Requires `curl`, `unzip`, and `python3` (stdlib only — no pip packages).

### Crop algorithm

For each zoom `z` in the source DB:

1. Compute XYZ tile range covering `WEST/SOUTH/EAST/NORTH`
2. Expand by ±1 tile and clamp to `[0, 2^z - 1]`
3. Convert XYZ `y` → MBTiles TMS `tile_row` (`(2^z - 1) - y`)
4. `INSERT` matching rows into a **new** SQLite DB (not in-place DELETE)
5. Copy metadata; **override** `bounds` / `center` (BBBike east bound is buggy: `0`)
6. `CREATE UNIQUE INDEX tile_index`, `ANALYZE`, `VACUUM`
7. Validate: format/bounds/center, index present, no dupes/empty blobs, **core**
   Cuba tiles (margin=0) all present, sample gzip decompress

Re-validate without re-cropping:

```bash
python3 scripts/crop_cuba_shortbread_mbtiles.py \
  --input scripts/.build/cuba-shortbread-raw.mbtiles \
  --output assets/maps/cuba.mbtiles \
  --validate-only
```

### Measured crop (2026-08-07)

| Metric | Raw BBBike | Cropped |
|--------|------------|---------|
| Tiles | 899,525 | **124,911** |
| File size | ~156 MB | **~80 MB** |

## App stack notes

- `vector_map_tiles_mbtiles` is **not** used (pins `latlong2` ^0.9).
- `sqlite3_flutter_libs` must stay on **0.5.x** while using `package:sqlite3` 2.x
  (0.6.x is an empty stub).
- Do **not** call `mbtiles.getMetadata()` — BBBike stores `version: "1.0"` and
  mbtiles 0.2 `int.parse` throws. Fixed zooms live on `CubaBasemap`.
- `CubaBasemapLoader` caches Neutrino theme + install path; MBTiles connection
  remains owned/disposed by `MapPage`.
- `VectorTileLayer` uses **`layerMode: raster`** (best FPS) with balanced caches
  for offline SQLite (24 MB / 32 parsed tiles / 50 MB file cache / substitution 2).
  Tune only in **`flutter run --profile`** — `concurrency` has no isolate effect
  in debug.
- Do not use Mapsforge `.map` files with this stack (out of scope for this
  optimization pass).

## Git LFS

`assets/maps/*.mbtiles` is tracked with Git LFS (`.gitattributes`).

```bash
brew install git-lfs   # if needed
git lfs install
git lfs track "assets/maps/*.mbtiles"
git lfs ls-files assets/maps/cuba.mbtiles
```

## Legacy raster pipeline

`scripts/build_cuba_basemap.py` generated an experimental raster WebP basemap
(option B) and is **deprecated** for production; prefer cropped Shortbread above.
