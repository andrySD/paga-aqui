import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:paga_aqui/features/map/data/cuba_basemap.dart';
import 'package:vector_tile_renderer/vector_tile_renderer.dart';

/// Process-wide Shortbread resources (install path + parsed Neutrino theme).
///
/// The disposable [MBTiles] connection stays owned by the map page — this
/// loader only caches work that is safe to share across map opens (theme
/// parse + [CubaBasemap.ensureInstalled] path).
class CubaBasemapLoader {
  CubaBasemapLoader._();

  static Future<CubaBasemapResources>? _inFlight;
  static CubaBasemapResources? _cached;
  static Theme? _cachedTheme;

  /// Returns installed path + theme. Concurrent callers share one Future.
  ///
  /// On failure the in-flight Future is cleared so a later open can retry.
  static Future<CubaBasemapResources> load() {
    final cached = _cached;
    if (cached != null) {
      return Future.value(cached);
    }
    return _inFlight ??= _load()
        .then((resources) {
          _cached = resources;
          _inFlight = null;
          return resources;
        })
        .catchError((Object error, StackTrace stackTrace) {
          _inFlight = null;
          Error.throwWithStackTrace(error, stackTrace);
        });
  }

  /// Clears memoized path/resources (e.g. before an explicit map retry).
  ///
  /// Does not delete the on-disk MBTiles copy. Theme stays cached unless
  /// [clearTheme] is true.
  static void reset({bool clearTheme = false}) {
    _cached = null;
    _inFlight = null;
    if (clearTheme) {
      _cachedTheme = null;
    }
  }

  /// Parsed Neutrino theme, cached for the process lifetime.
  static Future<Theme> loadTheme() async {
    final existing = _cachedTheme;
    if (existing != null) return existing;

    final styleJson = await rootBundle.loadString(CubaBasemap.styleAssetPath);
    final theme = ThemeReader().read(
      jsonDecode(styleJson) as Map<String, dynamic>,
    );
    _cachedTheme = theme;
    return theme;
  }

  /// Kick off install + theme parse without awaiting (call from [main]).
  static void prewarm() {
    unawaited(
      load().then<void>(
        (_) {},
        onError: (Object error, StackTrace stackTrace) {
          debugPrint('Cuba basemap prewarm failed: $error\n$stackTrace');
        },
      ),
    );
  }

  static Future<CubaBasemapResources> _load() async {
    final results = await Future.wait<Object>([
      CubaBasemap.ensureInstalled(),
      loadTheme(),
    ]);
    return CubaBasemapResources(
      path: results[0] as String,
      theme: results[1] as Theme,
    );
  }
}

/// Installed Shortbread path + parsed style theme.
class CubaBasemapResources {
  const CubaBasemapResources({
    required this.path,
    required this.theme,
  });

  final String path;
  final Theme theme;
}
