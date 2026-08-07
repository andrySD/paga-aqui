# Offline Cuba basemap (LEGACY — Shortbread)

> **Status:** Retired on Android in favor of native Mapsforge.
> See [`scripts/mapsforge_android_basemap.md`](mapsforge_android_basemap.md).

The previous stack shipped a **cropped Shortbread vector MBTiles** basemap of
Cuba with Neutrino styling via `vector_map_tiles`. Kept here only as historical
reference for crop/fetch scripts and the performance baseline procedure.

## Spec (legacy Shortbread)

| Item | Value |
|------|--------|
| Format | Vector MBTiles (gzip PBF / MVT), Shortbread schema |
| Source | [BBBike Cuba Shortbread](https://data.bbbike.org/osm/mbtiles/region/central-america/cuba/cuba.osm.mbtiles-shortbread.zip) |
| Crop | Cuba camera bounds `-85.0,19.7,-74.0,23.4` + **1 tile** margin per zoom |
| Style | VersaTiles **Neutrino**, source id `versatiles-shortbread` |
| Zoom | Native **0–14**; UI overzoom to **18**; camera `minZoom` **5** |
| Initial view | `CameraFit.bounds` with `minZoom: 6.2` |
| Install size | **~80 MB** after crop |

## Fetch / crop (legacy)

```bash
chmod +x scripts/fetch_cuba_shortbread.sh
./scripts/fetch_cuba_shortbread.sh
```

## Why it was replaced

On mid-range Android (Samsung A23 5G), Shortbread decode + style + rasterize in
Dart remained laggy after cache/concurrency tuning (issue #26). Mapsforge renders
tiles natively and avoids the Dart rasterization path.

## Performance baseline checklist

Use this when comparing Shortbread (historical) vs Mapsforge on device — always
**release/profile**, never debug:

```bash
flutter run --profile
flutter build apk --release
```

Record APK size, time to first map, pan Habana→Santiago jank, pinch 6→14, and
PSS with the map visible.
