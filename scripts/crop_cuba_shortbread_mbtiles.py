#!/usr/bin/env python3
"""Crop BBBike Shortbread MBTiles to Cuba bounds (+1 tile margin).

Reads a full Shortbread archive, writes a fresh SQLite MBTiles with only tiles
covering Cuba camera bounds (plus one native tile of padding per zoom), repairs
metadata bounds/center, creates tile_index, VACUUMs, and validates coverage.

Stdlib only (sqlite3 + math). No mercantile dependency.

Usage:
  python3 scripts/crop_cuba_shortbread_mbtiles.py \\
    --input scripts/.build/shortbread-out/cuba.mbtiles \\
    --output assets/maps/cuba.mbtiles
"""

from __future__ import annotations

import argparse
import gzip
import math
import os
import shutil
import sqlite3
import sys
import tempfile
from pathlib import Path

# Must stay in sync with lib/features/map/data/cuba_basemap.dart
WEST, SOUTH, EAST, NORTH = -85.0, 19.7, -74.0, 23.4
MARGIN = 1
CENTER_LON, CENTER_LAT, CENTER_ZOOM = -79.5, 21.5, 7
EXPECTED_MIN_ZOOM = 0
EXPECTED_MAX_ZOOM = 14


def lon_to_tile_x(lon: float, zoom: int) -> int:
    n = 1 << zoom
    return int((lon + 180.0) / 360.0 * n)


def lat_to_tile_y(lat: float, zoom: int) -> int:
    """XYZ (slippy-map) row; y=0 is north."""
    n = 1 << zoom
    lat_rad = math.radians(lat)
    y = (1.0 - math.asinh(math.tan(lat_rad)) / math.pi) / 2.0 * n
    return int(y)


def xyz_to_tms_y(y: int, zoom: int) -> int:
    return ((1 << zoom) - 1) - y


def tile_range_for_bounds(
    west: float,
    south: float,
    east: float,
    north: float,
    zoom: int,
    margin: int = 0,
) -> tuple[int, int, int, int]:
    """Return inclusive XYZ (x0, x1, y0, y1) clamped to the zoom grid."""
    max_index = (1 << zoom) - 1
    x0 = lon_to_tile_x(west, zoom)
    x1 = lon_to_tile_x(east, zoom)
    # north → smaller XYZ y; south → larger XYZ y
    y0 = lat_to_tile_y(north, zoom)
    y1 = lat_to_tile_y(south, zoom)
    if x0 > x1:
        x0, x1 = x1, x0
    if y0 > y1:
        y0, y1 = y1, y0
    x0 = max(0, x0 - margin)
    x1 = min(max_index, x1 + margin)
    y0 = max(0, y0 - margin)
    y1 = min(max_index, y1 + margin)
    return x0, x1, y0, y1


def tms_row_range(y0: int, y1: int, zoom: int) -> tuple[int, int]:
    """Inclusive TMS tile_row range for inclusive XYZ y0..y1."""
    tms0 = xyz_to_tms_y(y1, zoom)  # southern XYZ → smaller TMS
    tms1 = xyz_to_tms_y(y0, zoom)  # northern XYZ → larger TMS
    if tms0 > tms1:
        tms0, tms1 = tms1, tms0
    return tms0, tms1


def open_readonly(path: Path) -> sqlite3.Connection:
    uri = f"file:{path}?mode=ro"
    return sqlite3.connect(uri, uri=True)


def create_output_schema(conn: sqlite3.Connection) -> None:
    conn.executescript(
        """
        CREATE TABLE metadata (name text, value text, UNIQUE (name));
        CREATE TABLE tiles (
          zoom_level integer,
          tile_column integer,
          tile_row integer,
          tile_data blob
        );
        """
    )


def copy_metadata(src: sqlite3.Connection, dst: sqlite3.Connection) -> None:
    rows = src.execute("SELECT name, value FROM metadata").fetchall()
    overrides = {
        "bounds": f"{WEST},{SOUTH},{EAST},{NORTH}",
        "center": f"{CENTER_LON},{CENTER_LAT},{CENTER_ZOOM}",
    }
    by_name = {name: value for name, value in rows}
    by_name.update(overrides)
    # Ensure expected keys exist even if source omitted them.
    by_name.setdefault("format", "pbf")
    by_name.setdefault("minzoom", str(EXPECTED_MIN_ZOOM))
    by_name.setdefault("maxzoom", str(EXPECTED_MAX_ZOOM))
    by_name.setdefault("name", "Shortbread")
    by_name.setdefault("type", "baselayer")

    dst.executemany(
        "INSERT INTO metadata (name, value) VALUES (?, ?)",
        list(by_name.items()),
    )


def crop_tiles(src: sqlite3.Connection, dst: sqlite3.Connection) -> int:
    total = 0
    zooms = [
        row[0]
        for row in src.execute(
            "SELECT DISTINCT zoom_level FROM tiles ORDER BY zoom_level"
        )
    ]
    for z in zooms:
        x0, x1, y0, y1 = tile_range_for_bounds(
            WEST, SOUTH, EAST, NORTH, z, margin=MARGIN
        )
        tms0, tms1 = tms_row_range(y0, y1, z)
        rows = src.execute(
            """
            SELECT zoom_level, tile_column, tile_row, tile_data
            FROM tiles
            WHERE zoom_level = ?
              AND tile_column BETWEEN ? AND ?
              AND tile_row BETWEEN ? AND ?
            """,
            (z, x0, x1, tms0, tms1),
        ).fetchall()
        dst.executemany(
            """
            INSERT INTO tiles (zoom_level, tile_column, tile_row, tile_data)
            VALUES (?, ?, ?, ?)
            """,
            rows,
        )
        total += len(rows)
        print(
            f"  z{z}: kept {len(rows)} tiles "
            f"(x {x0}-{x1}, tms_y {tms0}-{tms1})",
            flush=True,
        )
    return total


def validate(
    path: Path,
    *,
    expected_min_tiles: int = 100_000,
    expected_max_tiles: int = 140_000,
) -> None:
    conn = open_readonly(path)
    try:
        meta = dict(conn.execute("SELECT name, value FROM metadata"))
        assert meta.get("format") == "pbf", f"format={meta.get('format')}"
        assert meta.get("minzoom") == str(EXPECTED_MIN_ZOOM)
        assert meta.get("maxzoom") == str(EXPECTED_MAX_ZOOM)
        assert meta.get("bounds") == f"{WEST},{SOUTH},{EAST},{NORTH}"
        assert meta.get("center") == (
            f"{CENTER_LON},{CENTER_LAT},{CENTER_ZOOM}"
        )

        indexes = {
            row[0]
            for row in conn.execute(
                "SELECT name FROM sqlite_master WHERE type='index'"
            )
        }
        assert "tile_index" in indexes, "missing tile_index"

        count = conn.execute("SELECT COUNT(*) FROM tiles").fetchone()[0]
        if not (expected_min_tiles <= count <= expected_max_tiles):
            raise AssertionError(
                f"tile count {count} outside "
                f"[{expected_min_tiles}, {expected_max_tiles}]"
            )

        dupes = conn.execute(
            """
            SELECT COUNT(*) - COUNT(DISTINCT
              zoom_level || '-' || tile_column || '-' || tile_row)
            FROM tiles
            """
        ).fetchone()[0]
        assert dupes == 0, f"duplicate tiles: {dupes}"

        empty = conn.execute(
            """
            SELECT COUNT(*) FROM tiles
            WHERE tile_data IS NULL OR LENGTH(tile_data) = 0
            """
        ).fetchone()[0]
        assert empty == 0, f"empty tile blobs: {empty}"

        # Core Cuba coverage (no margin) must be complete — compare counts.
        missing_core = 0
        for z in range(EXPECTED_MIN_ZOOM, EXPECTED_MAX_ZOOM + 1):
            x0, x1, y0, y1 = tile_range_for_bounds(
                WEST, SOUTH, EAST, NORTH, z, margin=0
            )
            tms0, tms1 = tms_row_range(y0, y1, z)
            expected = (x1 - x0 + 1) * (y1 - y0 + 1)
            present = conn.execute(
                """
                SELECT COUNT(*) FROM tiles
                WHERE zoom_level = ?
                  AND tile_column BETWEEN ? AND ?
                  AND tile_row BETWEEN ? AND ?
                """,
                (z, x0, x1, tms0, tms1),
            ).fetchone()[0]
            if present < expected:
                # Confirm which are missing (rare; BBBike should be complete).
                for x in range(x0, x1 + 1):
                    for y in range(y0, y1 + 1):
                        tms_y = xyz_to_tms_y(y, z)
                        row = conn.execute(
                            """
                            SELECT 1 FROM tiles
                            WHERE zoom_level = ? AND tile_column = ?
                              AND tile_row = ?
                            LIMIT 1
                            """,
                            (z, x, tms_y),
                        ).fetchone()
                        if row is None:
                            missing_core += 1
        assert missing_core == 0, f"missing core Cuba tiles: {missing_core}"


        # Spot-check gzip integrity on a sample of tiles.
        samples = conn.execute(
            """
            SELECT tile_data FROM tiles
            WHERE LENGTH(tile_data) > 20
            ORDER BY RANDOM()
            LIMIT 50
            """
        ).fetchall()
        for (blob,) in samples:
            if blob[:2] == b"\x1f\x8b":
                gzip.decompress(blob)
            # Some Shortbread tiles may already be raw PBF; accept either.

        print(
            f"Validation OK: {count} tiles, "
            f"{path.stat().st_size / (1024 * 1024):.1f} MiB",
            flush=True,
        )
    finally:
        conn.close()


def crop(input_path: Path, output_path: Path) -> None:
    if not input_path.is_file():
        raise FileNotFoundError(f"input not found: {input_path}")

    output_path.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="cuba-mbtiles-crop-") as tmp:
        tmp_db = Path(tmp) / "cuba.cropped.mbtiles"
        src = open_readonly(input_path)
        dst = sqlite3.connect(tmp_db)
        try:
            create_output_schema(dst)
            print("==> Copying metadata (with repaired bounds/center)", flush=True)
            copy_metadata(src, dst)
            print("==> Cropping tiles", flush=True)
            kept = crop_tiles(src, dst)
            print(f"==> Kept {kept} tiles total", flush=True)
            print("==> Creating tile_index", flush=True)
            dst.execute(
                """
                CREATE UNIQUE INDEX tile_index
                ON tiles (zoom_level, tile_column, tile_row)
                """
            )
            dst.commit()
            print("==> ANALYZE + VACUUM", flush=True)
            dst.execute("ANALYZE")
            dst.commit()
            # VACUUM cannot run inside a transaction on some builds; close first.
            dst.close()
            dst = sqlite3.connect(tmp_db)
            dst.execute("VACUUM")
            dst.commit()
        finally:
            src.close()
            try:
                dst.close()
            except Exception:
                pass

        print("==> Validating cropped DB", flush=True)
        validate(tmp_db)

        # Atomic replace into place.
        staging = output_path.with_suffix(output_path.suffix + ".tmp")
        if staging.exists():
            staging.unlink()
        shutil.copy2(tmp_db, staging)
        os.replace(staging, output_path)
        print(
            f"==> Wrote {output_path} "
            f"({output_path.stat().st_size / (1024 * 1024):.1f} MiB)",
            flush=True,
        )


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Crop Shortbread MBTiles to Cuba bounds (+1 tile margin)."
    )
    parser.add_argument(
        "--input",
        type=Path,
        required=True,
        help="Source Shortbread .mbtiles (raw BBBike extract)",
    )
    parser.add_argument(
        "--output",
        type=Path,
        required=True,
        help="Destination cropped .mbtiles",
    )
    parser.add_argument(
        "--validate-only",
        action="store_true",
        help="Only validate --output (ignore --input crop)",
    )
    args = parser.parse_args(argv)

    if args.validate_only:
        validate(args.output)
        return 0

    crop(args.input, args.output)
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except Exception as exc:  # noqa: BLE001 — CLI surface
        print(f"ERROR: {exc}", file=sys.stderr)
        raise SystemExit(1) from exc
