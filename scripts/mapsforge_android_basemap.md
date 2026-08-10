# Offline Cuba basemap (Mapsforge Android)

Android ships a **Mapsforge `.map`** basemap of Cuba, rendered by the native
Mapsforge `MapView` inside a Flutter `PlatformView`. Places still sync from
Supabase; the basemap is offline and bundled in the APK.

## Spec (current)

| Item | Value |
|------|--------|
| Format | Mapsforge binary OSM (`.map`) |
| Asset path | `android/app/src/main/assets/maps/cuba.map` |
| Install | Stream-copied once to `filesDir/maps/cuba.map` (versioned) |
| Size | **64,879,503 bytes (~62 MiB)** |
| SHA-256 | `c468dc8437a2f9bbed38cb7c458639188d03ca6032632dfc9defc76fd53ea79f` |
| Magic | `mapsforge binary OSM` |
| Theme | Light: stock `MapsforgeThemes.DEFAULT`. Dark: patched Cruiser `MapsforgeThemes.DARK` (land/bg fix). `DisplayModel` + View background follow theme (avoids #EEEEEE flash on zoom). Live switch → full `loadBasemap()`. |
| Library | Mapsforge **0.29.0** via JitPack (`com.github.mapsforge.mapsforge`) |
| License (lib) | LGPL-3.0 |
| License (data) | © OpenStreetMap contributors ([ODbL](https://www.openstreetmap.org/copyright)) |
| Zoom | min **5**, max **21**, initial floor **6.2** (fractional zoom enabled) |
| Bounds | west `-85.0`, south `19.7`, east `-74.0`, north `23.4` |
| Center | `21.5, -79.5` |
| Asset version | bump `MapsforgeMapAssetInstaller.ASSET_VERSION` when replacing the file |

Basemap updates ship with **app releases**. After replacing the `.map`, bump
`ASSET_VERSION` so devices re-copy the new file.

## Architecture

```
Flutter MapPage / MapBloc
        │ MethodChannel (per viewId)
Android MapsforgeMapPlatformView
        │
Mapsforge MapView + TileRendererLayer + native markers
        │
filesDir/maps/cuba.map  ← streamed from APK assets
```

Coordinates across the bridge are always WGS84 `lat` / `lng` doubles
(`LatLong(lat, lng)` on Android). Marker tip uses bottom-center anchor.

## Coordinate alignment diagnostic

Mapsforge and Shortbread both render **OSM** geometry. A visual offset vs Google
Maps is **not** automatically fixed by this migration.

Checklist (same place id):

1. Copy exact `lat` / `lng` from Supabase `places`.
2. Open them in Google Maps and [openstreetmap.org](https://www.openstreetmap.org).
3. Compare with the in-app marker and a fresh map tap at the same spot.
4. If OSM web ≈ app → OSM/Google data difference (expected).
5. If OSM web ≈ Google but app ≠ both → real projection/bridge bug (block release).

## Performance gate (Samsung A23 5G)

Measure **release** only (`flutter build apk --release` / `flutter run --release`).

### Baseline (Shortbread, before cutover)

Record:

| Metric | How |
|--------|-----|
| APK size | `ls -lh build/app/outputs/flutter-apk/app-release.apk` |
| Time to first map | Stopwatch from cold start → basemap visible |
| Pan Habana→Santiago | DevTools / subjective jank, ~2 s pan |
| Pinch zoom 6→14 | Count frames >16 ms if available |
| Memory PSS | `adb shell dumpsys meminfo com.asddev.paga_aqui` with map visible at z7 |

### Acceptance (Mapsforge)

Three release runs on A23 must show:

- ≥ **25%** reduction in jank / p95 frame time on the pan+zoom route
- First-map time not worse than baseline by more than **10%**
- No coordinate misalignment (diagnostic above)

If the gate fails, roll back via Git (do **not** ship both basemaps).

## PlatformView mode

Default: **Texture Layer** (`AndroidView`). Compare Hybrid Composition
(`PlatformViewLink` + `initSurfaceAndroidView`) only if gestures/jank regress.

User-location arrow heading is driven by Android `SensorManager` inside
`MapsforgeUserLocationLayer` (not Flutter / MethodChannel), so the arrow stays
responsive while tracking.

## Git LFS

```bash
git lfs track "android/app/src/main/assets/maps/*.map"
git lfs ls-files android/app/src/main/assets/maps/cuba.map
```

## Legacy Shortbread

The Shortbread MBTiles + `vector_map_tiles` stack was retired for Android
performance (issue #26). Historical notes:
[`scripts/offline_cuba_basemap.md`](offline_cuba_basemap.md).
