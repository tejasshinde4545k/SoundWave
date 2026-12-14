import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:soundwave/movies/data/models/movie_model.dart';
import 'package:soundwave/movies/data/models/playback_item_model.dart';
import 'package:soundwave/movies/data/models/user_profile_model.dart';
import 'package:soundwave/movies/domain/entities/movie_entity.dart';
import 'package:soundwave/movies/domain/entities/playback_item.dart';
import 'package:soundwave/movies/domain/entities/user_profile.dart';

/// Storage service for CineStream local data persistence.
///
/// CineStream is 100% open-access: No authentication is required.
/// All user-specific data (profiles, watchlist, continue watching, history)
/// is stored entirely in local persistent storage.
class CineStreamStorageService {
  CineStreamStorageService({SharedPreferences? preferences})
      : _prefsFuture = preferences != null
            ? Future.value(preferences)
            : SharedPreferences.getInstance();

  final Future<SharedPreferences> _prefsFuture;

  static const String _keyProfilesList = 'cinestream_profiles_list';
  static const String _keyActiveProfileId = 'cinestream_active_profile_id';
  static const String _keyActiveProfileName = 'cinestream_active_profile_name';
  static const String _keyOnboardingCompleted = 'cinestream_onboarding_completed';
  static const String _prefixWatchlist = 'cinestream_watchlist_';
  static const String _prefixContinueWatching = 'cinestream_continue_watching_';
  static const String _prefixHistory = 'cinestream_history_';
  static const String _prefixSearchHistory = 'cinestream_search_history_';

  // Settings Keys
  static const String _keyAutoplayNextEpisode = 'cinestream_settings_autoplay_next';
  static const String _keyPreferredOrientation = 'cinestream_settings_orientation';
  static const String _keySubtitlesEnabled = 'cinestream_settings_subtitles_enabled';
  static const String _keyPreferredSubtitleLang = 'cinestream_settings_sub_lang';
  static const String _keyRememberPosition = 'cinestream_settings_remember_pos';
  static const String _keyNotificationSettings = 'cinestream_settings_notifications';

  static const List<UserProfile> defaultProfiles = [
    UserProfile(id: 'profile_main', name: 'Main'),
    UserProfile(id: 'profile_family', name: 'Family', avatarIndex: 1),
    UserProfile(id: 'profile_kids', name: 'Kids', avatarIndex: 2, isKidsMode: true),
    UserProfile(id: 'profile_guest', name: 'Guest', avatarIndex: 3),
  ];

  // --- Profiles Management ---

  Future<List<UserProfile>> getProfiles() async {
    final prefs = await _prefsFuture;
    final jsonStr = prefs.getString(_keyProfilesList);
    if (jsonStr == null || jsonStr.isEmpty) {
      // Initialize with default profiles
      await saveProfiles(defaultProfiles);
      return List<UserProfile>.from(defaultProfiles);
    }
    try {
      final decoded = jsonDecode(jsonStr);
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map<UserProfile>((item) => UserProfileModel.fromJson(Map<String, dynamic>.from(item)))
            .toList();
      }
    } catch (_) {}
    return List<UserProfile>.from(defaultProfiles);
  }

  Future<void> saveProfiles(List<UserProfile> profiles) async {
    final prefs = await _prefsFuture;
    final jsonList = profiles.map((p) => UserProfileModel.fromEntity(p).toJson()).toList();
    await prefs.setString(_keyProfilesList, jsonEncode(jsonList));
  }

  Future<UserProfile> getActiveProfile() async {
    final profiles = await getProfiles();
    final activeId = await getActiveProfileId();
    for (final p in profiles) {
      if (p.id == activeId) return p;
    }
    return profiles.first;
  }

  Future<String?> getActiveProfileId() async {
    final prefs = await _prefsFuture;
    return prefs.getString(_keyActiveProfileId) ?? defaultProfiles.first.id;
  }

  Future<void> setActiveProfileId(String profileId) async {
    final prefs = await _prefsFuture;
    await prefs.setString(_keyActiveProfileId, profileId);
  }

  Future<String?> getActiveProfileName() async {
    final prefs = await _prefsFuture;
    return prefs.getString(_keyActiveProfileName) ?? defaultProfiles.first.name;
  }

  Future<void> setActiveProfileName(String name) async {
    final prefs = await _prefsFuture;
    await prefs.setString(_keyActiveProfileName, name);
  }

  // --- Watchlist per Profile ---

  Future<List<MovieEntity>> getWatchlist(String profileId) async {
    final prefs = await _prefsFuture;
    final jsonStr = prefs.getString('$_prefixWatchlist$profileId');
    if (jsonStr == null || jsonStr.isEmpty) return const [];
    try {
      final decoded = jsonDecode(jsonStr);
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map<MovieEntity>((item) => MovieModel.fromJson(Map<String, dynamic>.from(item)))
            .toList();
      }
    } catch (_) {}
    return const [];
  }

  Future<void> addToWatchlist(String profileId, MovieEntity movie) async {
    final current = await getWatchlist(profileId);
    if (current.any((m) => m.id == movie.id)) return;
    final updated = [movie, ...current];
    await _saveWatchlist(profileId, updated);
  }

  Future<void> removeFromWatchlist(String profileId, int movieId) async {
    final current = await getWatchlist(profileId);
    final updated = current.where((m) => m.id != movieId).toList();
    await _saveWatchlist(profileId, updated);
  }

  Future<bool> isInWatchlist(String profileId, int movieId) async {
    final current = await getWatchlist(profileId);
    return current.any((m) => m.id == movieId);
  }

  Future<void> _saveWatchlist(String profileId, List<MovieEntity> movies) async {
    final prefs = await _prefsFuture;
    final jsonList = movies.map((m) => MovieModel.fromEntity(m).toJson()).toList();
    await prefs.setString('$_prefixWatchlist$profileId', jsonEncode(jsonList));
  }

  // --- Continue Watching per Profile ---

  Future<List<PlaybackItem>> getContinueWatching(String profileId) async {
    final prefs = await _prefsFuture;
    final jsonStr = prefs.getString('$_prefixContinueWatching$profileId');
    if (jsonStr == null || jsonStr.isEmpty) return const [];
    try {
      final decoded = jsonDecode(jsonStr);
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map<PlaybackItem>((item) => PlaybackItemModel.fromJson(Map<String, dynamic>.from(item)))
            .toList();
      }
    } catch (_) {}
    return const [];
  }

  Future<void> updateContinueWatching(String profileId, PlaybackItem item) async {
    final current = await getContinueWatching(profileId);
    // Remove older entry for the same movie
    final filtered = current.where((p) => p.movie.id != item.movie.id).toList();
    final updated = [item, ...filtered];
    final prefs = await _prefsFuture;
    final jsonList = updated.map((p) => PlaybackItemModel.fromEntity(p).toJson()).toList();
    await prefs.setString('$_prefixContinueWatching$profileId', jsonEncode(jsonList));
  }

  Future<void> removeContinueWatching(String profileId, int movieId) async {
    final current = await getContinueWatching(profileId);
    final updated = current.where((p) => p.movie.id != movieId).toList();
    final prefs = await _prefsFuture;
    final jsonList = updated.map((p) => PlaybackItemModel.fromEntity(p).toJson()).toList();
    await prefs.setString('$_prefixContinueWatching$profileId', jsonEncode(jsonList));
  }

  // --- Playback History per Profile ---

  Future<List<PlaybackItem>> getPlaybackHistory(String profileId) async {
    final prefs = await _prefsFuture;
    final jsonStr = prefs.getString('$_prefixHistory$profileId');
    if (jsonStr == null || jsonStr.isEmpty) return const [];
    try {
      final decoded = jsonDecode(jsonStr);
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map<PlaybackItem>((item) => PlaybackItemModel.fromJson(Map<String, dynamic>.from(item)))
            .toList();
      }
    } catch (_) {}
    return const [];
  }

  Future<void> recordPlaybackHistory(String profileId, PlaybackItem item) async {
    final current = await getPlaybackHistory(profileId);
    final filtered = current.where((p) => p.movie.id != item.movie.id).toList();
    final updated = [item, ...filtered];
    final prefs = await _prefsFuture;
    final jsonList = updated.map((p) => PlaybackItemModel.fromEntity(p).toJson()).toList();
    await prefs.setString('$_prefixHistory$profileId', jsonEncode(jsonList));
  }

  // --- Search History per Profile ---

  Future<List<String>> getSearchHistory(String profileId) async {
    final prefs = await _prefsFuture;
    final jsonStr = prefs.getString('$_prefixSearchHistory$profileId');
    if (jsonStr == null || jsonStr.isEmpty) return const [];
    try {
      final decoded = jsonDecode(jsonStr);
      if (decoded is List) {
        return decoded.whereType<String>().toList();
      }
    } catch (_) {}
    return const [];
  }

  Future<void> addSearchQuery(String profileId, String query) async {
    final clean = query.trim();
    if (clean.isEmpty) return;
    final current = await getSearchHistory(profileId);
    final updated = [clean, ...current.where((q) => q.toLowerCase() != clean.toLowerCase())];
    // Keep max 20 recent searches
    final limited = updated.take(20).toList();
    final prefs = await _prefsFuture;
    await prefs.setString('$_prefixSearchHistory$profileId', jsonEncode(limited));
  }

  Future<void> removeSearchQuery(String profileId, String query) async {
    final current = await getSearchHistory(profileId);
    final updated = current.where((q) => q != query).toList();
    final prefs = await _prefsFuture;
    await prefs.setString('$_prefixSearchHistory$profileId', jsonEncode(updated));
  }

  Future<void> clearSearchHistory(String profileId) async {
    final prefs = await _prefsFuture;
    await prefs.remove('$_prefixSearchHistory$profileId');
  }

  // --- Onboarding Management ---

  Future<bool> isOnboardingCompleted() async {
    final prefs = await _prefsFuture;
    return prefs.getBool(_keyOnboardingCompleted) ?? false;
  }

  Future<void> setOnboardingCompleted(bool value) async {
    final prefs = await _prefsFuture;
    await prefs.setBool(_keyOnboardingCompleted, value);
  }

  // --- Application & Playback Settings ---

  Future<bool> getAutoplayNextEpisode() async {
    final prefs = await _prefsFuture;
    return prefs.getBool(_keyAutoplayNextEpisode) ?? true;
  }

  Future<void> setAutoplayNextEpisode(bool value) async {
    final prefs = await _prefsFuture;
    await prefs.setBool(_keyAutoplayNextEpisode, value);
  }

  Future<String> getPreferredOrientation() async {
    final prefs = await _prefsFuture;
    return prefs.getString(_keyPreferredOrientation) ?? 'auto';
  }

  Future<void> setPreferredOrientation(String value) async {
    final prefs = await _prefsFuture;
    await prefs.setString(_keyPreferredOrientation, value);
  }

  Future<bool> getSubtitlesEnabled() async {
    final prefs = await _prefsFuture;
    return prefs.getBool(_keySubtitlesEnabled) ?? false;
  }

  Future<void> setSubtitlesEnabled(bool value) async {
    final prefs = await _prefsFuture;
    await prefs.setBool(_keySubtitlesEnabled, value);
  }

  Future<String> getPreferredSubtitleLanguage() async {
    final prefs = await _prefsFuture;
    return prefs.getString(_keyPreferredSubtitleLang) ?? 'en';
  }

  Future<void> setPreferredSubtitleLanguage(String value) async {
    final prefs = await _prefsFuture;
    await prefs.setString(_keyPreferredSubtitleLang, value);
  }

  Future<bool> getRememberPosition() async {
    final prefs = await _prefsFuture;
    return prefs.getBool(_keyRememberPosition) ?? true;
  }

  Future<void> setRememberPosition(bool value) async {
    final prefs = await _prefsFuture;
    await prefs.setBool(_keyRememberPosition, value);
  }

  // --- Notification Settings ---

  Future<Map<String, dynamic>> getNotificationSettings() async {
    final prefs = await _prefsFuture;
    final jsonStr = prefs.getString(_keyNotificationSettings);
    if (jsonStr == null || jsonStr.isEmpty) {
      return {
        'enabled': true,
        'newReleases': true,
        'watchlistReminders': true,
        'continueWatchingReminders': true,
        'hour': 19,
        'minute': 0,
      };
    }
    try {
      final decoded = jsonDecode(jsonStr);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {}
    return {
      'enabled': true,
      'newReleases': true,
      'watchlistReminders': true,
      'continueWatchingReminders': true,
      'hour': 19,
      'minute': 0,
    };
  }

  Future<void> saveNotificationSettings(Map<String, dynamic> settings) async {
    final prefs = await _prefsFuture;
    await prefs.setString(_keyNotificationSettings, jsonEncode(settings));
  }

  // --- Profile History & Reset ---

  Future<void> clearProfileHistory(String profileId) async {
    final prefs = await _prefsFuture;
    await prefs.remove('$_prefixHistory$profileId');
    await prefs.remove('$_prefixContinueWatching$profileId');
  }

  Future<void> resetProfileData(String profileId) async {
    final prefs = await _prefsFuture;
    await prefs.remove('$_prefixHistory$profileId');
    await prefs.remove('$_prefixContinueWatching$profileId');
    await prefs.remove('$_prefixWatchlist$profileId');
    await prefs.remove('$_prefixSearchHistory$profileId');
  }

  // --- Cache Metrics & Safe Cleanup ---

  Future<int> getMetadataCacheSizeBytes() async {
    final prefs = await _prefsFuture;
    final keys = prefs.getKeys();
    var bytes = 0;
    for (final key in keys) {
      if (key.startsWith('cinestream_tmdb_cache_')) {
        final val = prefs.getString(key);
        if (val != null) bytes += val.length;
      }
    }
    return bytes;
  }

  Future<void> clearTemporaryCache() async {
    final prefs = await _prefsFuture;
    final keys = prefs.getKeys().where((k) => k.startsWith('cinestream_tmdb_cache_')).toList();
    for (final key in keys) {
      await prefs.remove(key);
    }
  }

  Future<void> clearAll() async {
    final prefs = await _prefsFuture;
    await prefs.remove(_keyProfilesList);
    await prefs.remove(_keyActiveProfileId);
    await prefs.remove(_keyOnboardingCompleted);
  }
}
