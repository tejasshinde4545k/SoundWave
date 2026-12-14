import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Cache abstraction for TMDB API requests with offline support and size metrics.
abstract class TmdbCache {
  /// Retrieve cached JSON response for key if present.
  /// If [allowExpired] is true, returns cached data even if expired (useful when offline).
  Future<dynamic> get(String key, {bool allowExpired = false});

  /// Store JSON response in cache with optional TTL.
  Future<void> set(String key, dynamic data, {Duration? ttl});

  /// Check whether cache contains valid non-expired entry for key.
  Future<bool> has(String key);

  /// Invalidate specific key.
  Future<void> remove(String key);

  /// Clear all cached responses.
  Future<void> clear();

  /// Estimated storage size of cached entries in bytes.
  Future<int> getEstimatedSizeBytes();

  /// Number of entries currently cached.
  Future<int> getEntryCount();
}

class _CacheEntry {
  _CacheEntry(this.data, this.expiry);

  factory _CacheEntry.fromJson(Map<String, dynamic> json) {
    return _CacheEntry(
      json['data'],
      DateTime.parse(json['expiry'] as String),
    );
  }

  final dynamic data;
  final DateTime expiry;

  bool get isExpired => DateTime.now().isAfter(expiry);

  Map<String, dynamic> toJson() => {
        'data': data,
        'expiry': expiry.toIso8601String(),
      };
}

/// Persistent cache implementation backed by SharedPreferences and an in-memory layer.
///
/// Ensures previously fetched movies, TV series, genres, and metadata remain available
/// when the application is launched without an active internet connection.
class PersistentTmdbCache implements TmdbCache {
  PersistentTmdbCache({
    SharedPreferences? preferences,
    this.defaultTtl = const Duration(minutes: 30),
  }) : _prefsFuture = preferences != null
            ? Future.value(preferences)
            : SharedPreferences.getInstance();

  final Future<SharedPreferences> _prefsFuture;
  final Duration defaultTtl;
  final Map<String, _CacheEntry> _memoryStore = {};

  static const String _keyPrefix = 'cinestream_tmdb_cache_';
  static const String _keyIndex = 'cinestream_tmdb_cache_index';

  Future<Set<String>> _getIndex(SharedPreferences prefs) async {
    final list = prefs.getStringList(_keyIndex) ?? [];
    return list.toSet();
  }

  Future<void> _saveIndex(SharedPreferences prefs, Set<String> index) async {
    await prefs.setStringList(_keyIndex, index.toList());
  }

  @override
  Future<dynamic> get(String key, {bool allowExpired = false}) async {
    // 1. Check in-memory store
    final memEntry = _memoryStore[key];
    if (memEntry != null) {
      if (!memEntry.isExpired || allowExpired) {
        return memEntry.data;
      }
      _memoryStore.remove(key);
    }

    // 2. Check persistent store
    final prefs = await _prefsFuture;
    final jsonStr = prefs.getString('$_keyPrefix$key');
    if (jsonStr == null || jsonStr.isEmpty) return null;

    try {
      final decoded = jsonDecode(jsonStr);
      if (decoded is Map<String, dynamic>) {
        final entry = _CacheEntry.fromJson(decoded);
        _memoryStore[key] = entry; // promote to memory
        if (!entry.isExpired || allowExpired) {
          return entry.data;
        }
      }
    } catch (_) {}
    return null;
  }

  @override
  Future<void> set(String key, dynamic data, {Duration? ttl}) async {
    final effectiveTtl = ttl ?? defaultTtl;
    final entry = _CacheEntry(data, DateTime.now().add(effectiveTtl));
    _memoryStore[key] = entry;

    try {
      final prefs = await _prefsFuture;
      final encoded = jsonEncode(entry.toJson());
      await prefs.setString('$_keyPrefix$key', encoded);

      final index = await _getIndex(prefs);
      if (index.add(key)) {
        await _saveIndex(prefs, index);
      }
    } catch (_) {}
  }

  @override
  Future<bool> has(String key) async {
    final data = await get(key);
    return data != null;
  }

  @override
  Future<void> remove(String key) async {
    _memoryStore.remove(key);
    final prefs = await _prefsFuture;
    await prefs.remove('$_keyPrefix$key');
    final index = await _getIndex(prefs);
    if (index.remove(key)) {
      await _saveIndex(prefs, index);
    }
  }

  @override
  Future<void> clear() async {
    _memoryStore.clear();
    final prefs = await _prefsFuture;
    final index = await _getIndex(prefs);
    for (final key in index) {
      await prefs.remove('$_keyPrefix$key');
    }
    await prefs.remove(_keyIndex);
  }

  @override
  Future<int> getEstimatedSizeBytes() async {
    final prefs = await _prefsFuture;
    final index = await _getIndex(prefs);
    var bytes = 0;
    for (final key in index) {
      final item = prefs.getString('$_keyPrefix$key');
      if (item != null) {
        bytes += item.length;
      }
    }
    return bytes;
  }

  @override
  Future<int> getEntryCount() async {
    final prefs = await _prefsFuture;
    final index = await _getIndex(prefs);
    return index.length;
  }
}

/// Legacy In-memory cache implementation with TTL expiration.
class InMemoryTmdbCache implements TmdbCache {
  InMemoryTmdbCache({this.defaultTtl = const Duration(minutes: 15)});

  final Duration defaultTtl;
  final Map<String, _CacheEntry> _store = {};

  @override
  Future<dynamic> get(String key, {bool allowExpired = false}) async {
    final entry = _store[key];
    if (entry == null) return null;
    if (entry.isExpired && !allowExpired) {
      _store.remove(key);
      return null;
    }
    return entry.data;
  }

  @override
  Future<void> set(String key, dynamic data, {Duration? ttl}) async {
    final effectiveTtl = ttl ?? defaultTtl;
    _store[key] = _CacheEntry(data, DateTime.now().add(effectiveTtl));
  }

  @override
  Future<bool> has(String key) async {
    final entry = _store[key];
    if (entry == null) return false;
    if (entry.isExpired) {
      _store.remove(key);
      return false;
    }
    return true;
  }

  @override
  Future<void> remove(String key) async {
    _store.remove(key);
  }

  @override
  Future<void> clear() async {
    _store.clear();
  }

  @override
  Future<int> getEstimatedSizeBytes() async {
    var size = 0;
    for (final entry in _store.values) {
      try {
        size += jsonEncode(entry.data).length;
      } catch (_) {
        size += 1024;
      }
    }
    return size;
  }

  @override
  Future<int> getEntryCount() async => _store.length;
}
