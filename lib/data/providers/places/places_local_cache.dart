import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum PlacesCacheStatus { valid, missing, corrupt }

/// On-disk places snapshot plus whether the ciphertext was readable.
class PlacesCacheSnapshot {
  const PlacesCacheSnapshot.valid(this.places)
    : status = PlacesCacheStatus.valid;

  const PlacesCacheSnapshot.missing()
    : status = PlacesCacheStatus.missing,
      places = const [];

  const PlacesCacheSnapshot.corrupt()
    : status = PlacesCacheStatus.corrupt,
      places = const [];

  final PlacesCacheStatus status;
  final List<Place> places;

  bool get isValid => status == PlacesCacheStatus.valid;
}

/// Encrypted on-disk cache for places (AES-256-GCM).
///
/// The AES key lives in [FlutterSecureStorage]; the ciphertext blob is a file
/// under app documents. JSON encode/decode and crypto run in an isolate.
class PlacesLocalCache {
  PlacesLocalCache({
    required FlutterSecureStorage secureStorage,
    required SharedPreferences prefs,
    required this.backendId,
    Future<Directory> Function()? documentsDirectory,
    Future<String?> Function(String key)? secureRead,
    Future<void> Function(String key, String value)? secureWrite,
  }) : _secureStorage = secureStorage,
       _prefs = prefs,
       _documentsDirectory =
           documentsDirectory ?? getApplicationDocumentsDirectory,
       _secureRead = secureRead,
       _secureWrite = secureWrite;

  static const _aesKeyStorageKey = 'places_aes_key';
  static const _cacheFileName = 'places_cache.enc';
  static const _hintSeenPrefsKey = 'places_refresh_hint_seen';
  static const _lastSyncedAtPrefsKey = 'places_last_synced_at';
  static const _backendIdPrefsKey = 'places_cache_backend_id';

  /// Supabase project URL. Cache from another backend must not be reused.
  final String backendId;

  final FlutterSecureStorage _secureStorage;
  final SharedPreferences _prefs;
  final Future<Directory> Function() _documentsDirectory;
  final Future<String?> Function(String key)? _secureRead;
  final Future<void> Function(String key, String value)? _secureWrite;

  final _algorithm = AesGcm.with256bits();

  Future<File> _cacheFile() async {
    final dir = await _documentsDirectory();
    return File('${dir.path}/$_cacheFileName');
  }

  Future<String?> _readSecure(String key) {
    final override = _secureRead;
    if (override != null) return override(key);
    return _secureStorage.read(key: key);
  }

  Future<void> _writeSecure(String key, String value) {
    final override = _secureWrite;
    if (override != null) return override(key, value);
    return _secureStorage.write(key: key, value: value);
  }

  Future<SecretKey> _loadOrCreateKey() async {
    final existing = await _readSecure(_aesKeyStorageKey);
    if (existing != null && existing.isNotEmpty) {
      final bytes = base64Decode(existing);
      return SecretKey(bytes);
    }
    final key = await _algorithm.newSecretKey();
    final bytes = await key.extractBytes();
    await _writeSecure(_aesKeyStorageKey, base64Encode(bytes));
    return SecretKey(bytes);
  }

  /// Returns cached places, or an empty list if missing/corrupt.
  Future<List<Place>> read() async {
    final snapshot = await readSnapshot();
    return snapshot.isValid ? snapshot.places : const [];
  }

  /// Distinguishes a readable snapshot (including empty) from loss or corruption.
  Future<PlacesCacheSnapshot> readSnapshot() async {
    try {
      final file = await _cacheFile();
      if (!await file.exists()) {
        return const PlacesCacheSnapshot.missing();
      }
      final blob = await file.readAsBytes();
      if (blob.isEmpty) {
        return const PlacesCacheSnapshot.corrupt();
      }

      final key = await _loadOrCreateKey();
      final keyBytes = await key.extractBytes();
      final maps = await Isolate.run(
        () => _decryptAndDecodePlaces(
          keyBytes: Uint8List.fromList(keyBytes),
          blob: Uint8List.fromList(blob),
          nonceLength: AesGcm.with256bits().nonceLength,
          macLength: AesGcm.with256bits().macAlgorithm.macLength,
        ),
      );
      return PlacesCacheSnapshot.valid(
        maps.map(Place.fromJson).toList(growable: false),
      );
    } catch (_) {
      return const PlacesCacheSnapshot.corrupt();
    }
  }

  /// Replaces the entire cache, including a valid encrypted empty snapshot.
  Future<void> write(List<Place> places) async {
    final file = await _cacheFile();
    final key = await _loadOrCreateKey();
    final keyBytes = await key.extractBytes();
    final jsonMaps = places.map((p) => p.toJson()).toList(growable: false);
    final blob = await Isolate.run(
      () => _encodeAndEncryptPlaces(
        keyBytes: Uint8List.fromList(keyBytes),
        placesJson: jsonMaps,
      ),
    );

    final temp = File('${file.path}.tmp');
    await temp.writeAsBytes(blob, flush: true);
    await temp.rename(file.path);
  }

  /// Aligns on-disk cache with [backendId].
  ///
  /// Incremental `sync_places` only reports `is_hidden` rows as deletions.
  /// A TRUNCATE or a flavor switch (same Android id, other Supabase URL)
  /// leaves `deleted_ids` empty, so a stale cache would otherwise survive.
  ///
  /// A missing stored id is an upgrade from before this key existed: keep the
  /// ciphertext (offline map stays) and drop the sync cursor so the next sync
  /// is a full snapshot. Wipe only when a previous backend URL is stored and
  /// it differs.
  Future<void> bindBackend() async {
    if (backendId.isEmpty) return;
    final stored = _prefs.getString(_backendIdPrefsKey)?.trim() ?? '';
    if (stored == backendId) return;
    if (stored.isNotEmpty) {
      await write(const []);
    }
    await writeLastSyncedAt(null);
    await _prefs.setString(_backendIdPrefsKey, backendId);
  }

  /// Inserts or replaces a place by id, then persists the full list.
  Future<void> upsert(Place place) async {
    final current = await read();
    final next = <Place>[
      for (final p in current)
        if (p.id != place.id) p,
      place,
    ];
    await write(next);
  }

  /// Last successful server sync cursor, or null before first sync.
  DateTime? readLastSyncedAt() {
    final raw = _prefs.getString(_lastSyncedAtPrefsKey);
    if (raw == null || raw.isEmpty) return null;
    return DateTime.parse(raw).toUtc();
  }

  Future<void> writeLastSyncedAt(DateTime? value) async {
    if (value == null) {
      await _prefs.remove(_lastSyncedAtPrefsKey);
      return;
    }
    await _prefs.setString(
      _lastSyncedAtPrefsKey,
      value.toUtc().toIso8601String(),
    );
  }

  /// Merges [upserts] by id and removes [deletedIds], persisting the result.
  Future<List<Place>> applySyncDelta({
    required List<Place> upserts,
    required List<String> deletedIds,
  }) async {
    final deleted = deletedIds.toSet();
    var next = <Place>[
      for (final p in await read())
        if (!deleted.contains(p.id)) p,
    ];
    for (final place in upserts) {
      next = [
        for (final p in next)
          if (p.id != place.id) p,
        place,
      ];
    }
    final visible = next.where((p) => !p.isHidden).toList(growable: false);
    await write(visible);
    return visible;
  }

  bool get isRefreshHintSeen => _prefs.getBool(_hintSeenPrefsKey) ?? false;

  Future<void> markRefreshHintSeen() async {
    await _prefs.setBool(_hintSeenPrefsKey, true);
  }
}

Future<Uint8List> _encodeAndEncryptPlaces({
  required Uint8List keyBytes,
  required List<Map<String, dynamic>> placesJson,
}) async {
  final algorithm = AesGcm.with256bits();
  final json = jsonEncode(placesJson);
  final secretBox = await algorithm.encrypt(
    utf8.encode(json),
    secretKey: SecretKey(keyBytes),
  );
  return Uint8List.fromList(secretBox.concatenation());
}

Future<List<Map<String, dynamic>>> _decryptAndDecodePlaces({
  required Uint8List keyBytes,
  required Uint8List blob,
  required int nonceLength,
  required int macLength,
}) async {
  final algorithm = AesGcm.with256bits();
  final secretBox = SecretBox.fromConcatenation(
    blob,
    nonceLength: nonceLength,
    macLength: macLength,
  );
  final clear = await algorithm.decrypt(
    secretBox,
    secretKey: SecretKey(keyBytes),
  );
  final decoded = jsonDecode(utf8.decode(clear));
  if (decoded is! List) {
    throw const FormatException('Places cache JSON root is not a list');
  }
  return decoded
      .map((e) => Map<String, dynamic>.from(e as Map))
      .toList(growable: false);
}
