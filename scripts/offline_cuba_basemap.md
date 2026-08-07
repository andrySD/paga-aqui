# Offline Cuba basemap

## Current: option A (Shortbread vector)

- Asset: `assets/maps/cuba.mbtiles` (~156 MB, PBF Shortbread, z0–14)
- Style: `assets/maps/styles/neutrino.json` (source id `versatiles-shortbread`)
- Fetch: `scripts/fetch_cuba_shortbread.sh`
- Runtime: `MbtilesVectorTileProvider` + `VectorTileLayer`
- `CubaBasemap.assetVersion = 4` (bump after the raster B trial so devices re-copy)
- Initial view: `CameraFit.bounds` on Cuba clamp bounds (island fills the screen; minZoom 5 still allows zoom out)

Checkpoint commit: **`fb9a777`**.

Do not call `mbtiles.getMetadata()` — BBBike stores `version: "1.0"` and mbtiles 0.2 `int.parse` throws.

## Deprecated: option B (raster WebP)

Tried for older-phone performance; street quality was not acceptable. Rebuild script remains at `scripts/build_cuba_basemap.py` for reference only.

## Git LFS

`assets/maps/*.mbtiles` is tracked with Git LFS (`.gitattributes`).
