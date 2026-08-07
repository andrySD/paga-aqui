#!/usr/bin/env python3
"""Build a raster MBTiles basemap of Cuba (z5–z12) from a filtered OSM GeoJSON.

Requires: mercantile, Pillow, shapely
Input:  scripts/.build/cuba-map.geojson (+ optional land polygon)
Output: assets/maps/cuba.mbtiles

See scripts/build_cuba_basemap.md for the full pipeline.
"""

from __future__ import annotations

import argparse
import json
import math
import sqlite3
import struct
import sys
import zlib
from collections import defaultdict
from pathlib import Path

import mercantile
from PIL import Image, ImageDraw, ImageFont
from shapely.geometry import LineString, MultiLineString, MultiPolygon, Point, Polygon, shape
from shapely.ops import unary_union
from shapely.prepared import prep

# Cuba coverage (WGS84)
WEST, SOUTH, EAST, NORTH = -85.0, 19.7, -74.0, 23.4
MIN_ZOOM, MAX_ZOOM = 5, 13
TILE_SIZE = 256
WEBP_QUALITY = 80

# Soft OSM-like palette (readable streets, moderate JPEG size)
OCEAN = (170, 211, 223)
LAND = (242, 239, 233)
COAST = (160, 190, 200)
RIVER = (170, 211, 223)
ROAD_CASING = (200, 200, 200)
ROAD_FILL = {
    "motorway": (232, 146, 62),
    "trunk": (232, 164, 80),
    "primary": (232, 196, 80),
    "secondary": (255, 255, 255),
    "tertiary": (255, 255, 255),
    "residential": (255, 255, 255),
    "unclassified": (255, 255, 255),
    "default": (255, 255, 255),
}
ROAD_WIDTH = {
    # (casing, fill) in px at z12; scaled down at lower zooms
    "motorway": (5, 3),
    "trunk": (4.5, 2.5),
    "primary": (4, 2.2),
    "secondary": (3.2, 1.8),
    "tertiary": (2.8, 1.5),
    "residential": (2.2, 1.2),
    "unclassified": (2.2, 1.2),
    "default": (1.8, 1.0),
}
PLACE_FILL = (60, 60, 60)

MAJOR_HIGHWAYS = {
    "motorway",
    "trunk",
    "primary",
    "secondary",
    "tertiary",
    "motorway_link",
    "trunk_link",
    "primary_link",
    "secondary_link",
}


def lonlat_to_world_px(lon: float, lat: float, zoom: int) -> tuple[float, float]:
    n = 2.0**zoom
    x = (lon + 180.0) / 360.0 * n * TILE_SIZE
    lat_rad = math.radians(lat)
    y = (1.0 - math.asinh(math.tan(lat_rad)) / math.pi) / 2.0 * n * TILE_SIZE
    return x, y


def scale_width(base: float, zoom: int) -> float:
    # Thin out roads at low zooms
    factor = max(0.35, (zoom - 4) / 8)
    return max(0.5, base * factor)


def highway_class(highway: str | None) -> str:
    if not highway:
        return "default"
    if highway.endswith("_link"):
        return highway.replace("_link", "")
    if highway in ROAD_WIDTH:
        return highway
    if highway in {"living_street", "service", "track", "footway", "path", "cycleway", "steps"}:
        return "default"
    return "default"


def load_features(geojson_path: Path) -> tuple[list, list, list, list]:
    print(f"Loading {geojson_path} …", flush=True)
    data = json.loads(geojson_path.read_text())
    roads: list[tuple[str, object]] = []
    coast: list[object] = []
    rivers: list[object] = []
    places: list[tuple[str, str, object]] = []

    for feat in data["features"]:
        props = feat.get("properties") or {}
        geom = feat.get("geometry")
        if not geom:
            continue
        try:
            g = shape(geom)
        except Exception:
            continue
        if g.is_empty:
            continue

        if props.get("natural") == "coastline":
            coast.append(g)
            continue
        if props.get("waterway") in {"river", "canal"}:
            rivers.append(g)
            continue
        if props.get("highway"):
            roads.append(
                (
                    highway_class(props["highway"]),
                    (props.get("name") or props.get("name:es") or "").strip(),
                    g,
                )
            )
            continue
        place = props.get("place")
        if place in {"city", "town", "village", "hamlet", "suburb"} and props.get("name"):
            places.append((place, props["name"], g))

    print(
        f"  roads={len(roads)} coast={len(coast)} rivers={len(rivers)} places={len(places)}",
        flush=True,
    )
    return roads, coast, rivers, places


def load_land_polygon(path: Path | None) -> object | None:
    if path is None or not path.exists():
        return None
    data = json.loads(path.read_text())
    geoms = []
    for feat in data.get("features", [data] if data.get("type") == "Feature" else []):
        props = feat.get("properties") or {}
        name = (props.get("ADMIN") or props.get("name") or props.get("NAME") or "").lower()
        iso = (props.get("ISO_A2") or props.get("iso_a2") or props.get("ISO3166-1-Alpha-2") or "").upper()
        if iso == "CU" or name == "cuba":
            geoms.append(shape(feat["geometry"]))
    if not geoms and data.get("type") == "FeatureCollection" and len(data.get("features", [])) == 1:
        geoms.append(shape(data["features"][0]["geometry"]))
    if not geoms:
        return None
    land = unary_union(geoms)
    print(f"Land polygon loaded ({land.geom_type})", flush=True)
    return land


def index_by_tile(geoms_with_meta: list, min_zoom: int, max_zoom: int):
    """Bucket geometries by intersecting tile at max_zoom for fast lookup."""
    buckets: dict[tuple[int, int, int], list] = defaultdict(list)
    for item in geoms_with_meta:
        geom = item[-1]
        minx, miny, maxx, maxy = geom.bounds
        for z in range(min_zoom, max_zoom + 1):
            # Only index at max zoom; lower zooms query by expanding
            pass
        # Index at MAX_ZOOM only
        for tile in mercantile.tiles(minx, miny, maxx, maxy, zooms=max_zoom):
            buckets[(max_zoom, tile.x, tile.y)].append(item)
    return buckets


def items_for_tile(buckets, z: int, x: int, y: int, max_zoom: int) -> list:
    if z == max_zoom:
        return buckets.get((max_zoom, x, y), [])
    # Gather child tiles at max_zoom
    scale = 2 ** (max_zoom - z)
    x0, y0 = x * scale, y * scale
    items = []
    seen = set()
    for dx in range(scale):
        for dy in range(scale):
            key = (max_zoom, x0 + dx, y0 + dy)
            for item in buckets.get(key, []):
                iid = id(item)
                if iid not in seen:
                    seen.add(iid)
                    items.append(item)
    return items


def project_coords(coords, zoom: int, origin_x: float, origin_y: float):
    pts = []
    for lon, lat in coords:
        wx, wy = lonlat_to_world_px(lon, lat, zoom)
        pts.append((wx - origin_x, wy - origin_y))
    return pts


def draw_lines(draw, geom, zoom, origin_x, origin_y, fill, width):
    if width < 0.5:
        return
    geoms = []
    if isinstance(geom, LineString):
        geoms = [geom]
    elif isinstance(geom, MultiLineString):
        geoms = list(geom.geoms)
    elif isinstance(geom, Polygon):
        geoms = [geom.exterior]
    elif isinstance(geom, MultiPolygon):
        geoms = [p.exterior for p in geom.geoms]
    else:
        return
    for g in geoms:
        coords = list(g.coords)
        if len(coords) < 2:
            continue
        pts = project_coords(coords, zoom, origin_x, origin_y)
        # Skip if entirely outside tile with margin
        xs = [p[0] for p in pts]
        ys = [p[1] for p in pts]
        if max(xs) < -8 or min(xs) > TILE_SIZE + 8 or max(ys) < -8 or min(ys) > TILE_SIZE + 8:
            continue
        draw.line(pts, fill=fill, width=max(1, int(round(width))), joint="curve")


def draw_polygon(draw, geom, zoom, origin_x, origin_y, fill):
    geoms = list(geom.geoms) if isinstance(geom, MultiPolygon) else [geom]
    for poly in geoms:
        if not isinstance(poly, Polygon):
            continue
        pts = project_coords(list(poly.exterior.coords), zoom, origin_x, origin_y)
        if len(pts) >= 3:
            draw.polygon(pts, fill=fill)


def render_tile(
    z: int,
    x: int,
    y: int,
    land,
    land_prep,
    road_buckets,
    coast_buckets,
    river_buckets,
    places,
    max_zoom: int,
) -> bytes:
    img = Image.new("RGB", (TILE_SIZE, TILE_SIZE), OCEAN)
    draw = ImageDraw.Draw(img)
    bounds = mercantile.bounds(x, y, z)
    origin_x = x * TILE_SIZE
    origin_y = y * TILE_SIZE

    # Land fill
    if land is not None:
        tile_poly = Polygon(
            [
                (bounds.west, bounds.south),
                (bounds.east, bounds.south),
                (bounds.east, bounds.north),
                (bounds.west, bounds.north),
            ]
        )
        if land_prep.intersects(tile_poly):
            inter = land.intersection(tile_poly)
            if not inter.is_empty:
                draw_polygon(draw, inter, z, origin_x, origin_y, LAND)
    else:
        # Fallback: light land everywhere (roads still useful)
        img = Image.new("RGB", (TILE_SIZE, TILE_SIZE), LAND)
        draw = ImageDraw.Draw(img)

    # Rivers
    for (geom,) in items_for_tile(river_buckets, z, x, y, max_zoom):
        w = scale_width(2.0 if z >= 10 else 1.2, z)
        draw_lines(draw, geom, z, origin_x, origin_y, RIVER, w)

    # Coastline hint
    for (geom,) in items_for_tile(coast_buckets, z, x, y, max_zoom):
        draw_lines(draw, geom, z, origin_x, origin_y, COAST, scale_width(1.5, z))

    # Roads — casing then fill; filter minor roads at low zoom
    road_items = items_for_tile(road_buckets, z, x, y, max_zoom)
    for pass_name in ("casing", "fill"):
        for cls, _name, geom in road_items:
            if z < 10 and cls not in {
                "motorway",
                "trunk",
                "primary",
                "secondary",
                "tertiary",
            }:
                continue
            if z < 8 and cls not in {"motorway", "trunk", "primary", "secondary"}:
                continue
            if z < 7 and cls not in {"motorway", "trunk", "primary"}:
                continue
            casing_w, fill_w = ROAD_WIDTH.get(cls, ROAD_WIDTH["default"])
            zoom_boost = 1.15 if z >= 13 else 1.0
            if pass_name == "casing":
                draw_lines(
                    draw,
                    geom,
                    z,
                    origin_x,
                    origin_y,
                    ROAD_CASING,
                    scale_width(casing_w, z) * zoom_boost,
                )
            else:
                draw_lines(
                    draw,
                    geom,
                    z,
                    origin_x,
                    origin_y,
                    ROAD_FILL.get(cls, ROAD_FILL["default"]),
                    scale_width(fill_w, z) * zoom_boost,
                )

    try:
        font = ImageFont.load_default()
    except Exception:
        font = None

    # Street name labels (major from z12, more streets from z13)
    if font and z >= 12:
        labeled = 0
        for cls, name, geom in road_items:
            if not name or labeled >= 14:
                continue
            if z < 13 and cls not in {"motorway", "trunk", "primary", "secondary", "tertiary"}:
                continue
            if z >= 13 and cls == "default":
                continue
            try:
                mid = geom.interpolate(0.5, normalized=True)
            except Exception:
                continue
            lon, lat = mid.x, mid.y
            if not (bounds.west <= lon <= bounds.east and bounds.south <= lat <= bounds.north):
                continue
            px, py = lonlat_to_world_px(lon, lat, z)
            tx, ty = px - origin_x, py - origin_y
            if tx < 8 or tx > TILE_SIZE - 8 or ty < 8 or ty > TILE_SIZE - 8:
                continue
            label = name if len(name) <= 22 else name[:20] + "…"
            draw.text((tx + 1, ty + 1), label, fill=(255, 255, 255), font=font)
            draw.text((tx, ty), label, fill=PLACE_FILL, font=font)
            labeled += 1

    # Place labels (cities/towns from z7+, villages from z10+)
    if z >= 7 and font is not None:
        for place_kind, name, geom in places:
            if place_kind in {"village", "hamlet", "suburb"} and z < 10:
                continue
            if place_kind == "town" and z < 8:
                continue
            if not isinstance(geom, Point):
                try:
                    geom = geom.centroid
                except Exception:
                    continue
            lon, lat = geom.x, geom.y
            if not (bounds.west <= lon <= bounds.east and bounds.south <= lat <= bounds.north):
                continue
            px, py = lonlat_to_world_px(lon, lat, z)
            tx, ty = px - origin_x, py - origin_y
            r = 2 if place_kind == "city" else 1
            draw.ellipse((tx - r, ty - r, tx + r, ty + r), fill=PLACE_FILL)
            if z >= 8:
                draw.text((tx + 4, ty - 6), name, fill=PLACE_FILL, font=font)

    from io import BytesIO

    buf = BytesIO()
    img.save(buf, format="WEBP", quality=WEBP_QUALITY, method=4)
    return buf.getvalue()


def write_mbtiles(path: Path, tiles: dict[tuple[int, int, int], bytes], metadata: dict):
    if path.exists():
        path.unlink()
    path.parent.mkdir(parents=True, exist_ok=True)
    conn = sqlite3.connect(path)
    cur = conn.cursor()
    cur.execute(
        "CREATE TABLE metadata (name TEXT, value TEXT)"
    )
    cur.execute(
        "CREATE TABLE tiles (zoom_level INTEGER, tile_column INTEGER, tile_row INTEGER, tile_data BLOB)"
    )
    cur.execute(
        "CREATE UNIQUE INDEX tile_index ON tiles (zoom_level, tile_column, tile_row)"
    )
    for k, v in metadata.items():
        cur.execute("INSERT INTO metadata (name, value) VALUES (?, ?)", (k, v))
    # MBTiles uses TMS y
    rows = []
    for (z, x, y), data in tiles.items():
        tms_y = (2**z - 1) - y
        rows.append((z, x, tms_y, data))
    cur.executemany(
        "INSERT INTO tiles (zoom_level, tile_column, tile_row, tile_data) VALUES (?, ?, ?, ?)",
        rows,
    )
    conn.commit()
    conn.close()


def main() -> int:
    root = Path(__file__).resolve().parents[1]
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--geojson",
        type=Path,
        default=root / "scripts/.build/cuba-map.geojson",
    )
    parser.add_argument(
        "--land",
        type=Path,
        default=root / "scripts/.build/cuba-land.geojson",
        help="FeatureCollection with Cuba land polygon (optional)",
    )
    parser.add_argument(
        "--output",
        type=Path,
        default=root / "assets/maps/cuba.mbtiles",
    )
    parser.add_argument("--min-zoom", type=int, default=MIN_ZOOM)
    parser.add_argument("--max-zoom", type=int, default=MAX_ZOOM)
    args = parser.parse_args()

    if not args.geojson.exists():
        print(f"Missing {args.geojson}. Run the prep steps in build_cuba_basemap.md", file=sys.stderr)
        return 1

    roads, coast, rivers, places = load_features(args.geojson)
    land = load_land_polygon(args.land if args.land.exists() else None)
    land_prep = prep(land) if land is not None else None

    print("Indexing geometries by tile …", flush=True)
    road_buckets = index_by_tile(roads, args.min_zoom, args.max_zoom)
    coast_buckets = index_by_tile([(g,) for g in coast], args.min_zoom, args.max_zoom)
    river_buckets = index_by_tile([(g,) for g in rivers], args.min_zoom, args.max_zoom)

    tiles: dict[tuple[int, int, int], bytes] = {}
    total = 0
    for z in range(args.min_zoom, args.max_zoom + 1):
        tile_list = list(mercantile.tiles(WEST, SOUTH, EAST, NORTH, zooms=z))
        print(f"Rendering z{z} ({len(tile_list)} tiles) …", flush=True)
        for i, t in enumerate(tile_list, 1):
            data = render_tile(
                t.z,
                t.x,
                t.y,
                land,
                land_prep,
                road_buckets,
                coast_buckets,
                river_buckets,
                places,
                args.max_zoom,
            )
            tiles[(t.z, t.x, t.y)] = data
            total += 1
            if i % 200 == 0 or i == len(tile_list):
                print(f"  {i}/{len(tile_list)}", flush=True)

    center_lon = (WEST + EAST) / 2
    center_lat = (SOUTH + NORTH) / 2
    metadata = {
        "name": "Paga Aquí — Cuba basemap",
        "format": "webp",
        "bounds": f"{WEST},{SOUTH},{EAST},{NORTH}",
        "center": f"{center_lon},{center_lat},{args.min_zoom + 1}",
        "minzoom": str(args.min_zoom),
        "maxzoom": str(args.max_zoom),
        "attribution": "© OpenStreetMap contributors (ODbL)",
        "type": "baselayer",
        "version": "1",
        "description": "Offline raster basemap of Cuba for Paga Aquí (WebP z5–z13)",
    }
    print(f"Writing {args.output} ({total} tiles) …", flush=True)
    write_mbtiles(args.output, tiles, metadata)
    size_mb = args.output.stat().st_size / (1024 * 1024)
    print(f"Done: {args.output} ({size_mb:.1f} MB)", flush=True)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
