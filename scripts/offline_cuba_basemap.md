# Offline Cuba basemap (Shortbread vector)

The app ships a **Shortbread vector MBTiles** basemap of Cuba so the map works without network. Online sync is for **places only** (see issue #20 for local place cache).

## Spec (current)

| Item | Value |
|------|--------|
| Format | Vector MBTiles (gzip PBF / MVT), Shortbread schema |
| Source | [BBBike Cuba Shortbread](https://data.bbbike.org/osm/mbtiles/region/central-america/cuba/cuba.osm.mbtiles-shortbread.zip) |
| Style | VersaTiles **Neutrino** (`assets/maps/styles/neutrino.json`), source id `versatiles-shortbread` |
| Coverage | Cuba (camera clamped in app) |
| Zoom | Native **0–14** in the archive; UI overzoom to **18** |
| License | © OpenStreetMap contributors ([ODbL](https://www.openstreetmap.org/copyright)); extract via BBBike |
| Install size | **~156 MB** asset (measure after each fetch) |
| Runtime | Asset copied once to app support dir; `mbtiles` + custom `MbtilesVectorTileProvider` + `vector_map_tiles` 9-beta |

Basemap updates ship with **app releases**. After replacing the asset, bump `CubaBasemap.assetVersion` in [`lib/features/map/data/cuba_basemap.dart`](../lib/features/map/data/cuba_basemap.dart).

## Fetch / update

```bash
chmod +x scripts/fetch_cuba_shortbread.sh
./scripts/fetch_cuba_shortbread.sh
```

Requires `curl` and `unzip`. Intermediates go to `scripts/.build/` (gitignored).

## Git LFS

The `.mbtiles` file is large. Track with Git LFS:

```bash
brew install git-lfs   # if needed
git lfs install
git lfs track "assets/maps/*.mbtiles"
```

`.gitattributes` should contain `assets/maps/*.mbtiles filter=lfs ...`.

## App stack notes

- `vector_map_tiles_mbtiles` is **not** used (pins `latlong2` ^0.9).
- `sqlite3_flutter_libs` must stay on **0.5.x** while using `package:sqlite3` 2.x (0.6.x is an empty stub).
- Do not use Mapsforge `.map` files with this stack.

## Legacy raster pipeline

`scripts/build_cuba_basemap.py` generated an experimental raster basemap and is **deprecated** for production; prefer Shortbread vector above.
