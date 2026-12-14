import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:soundwave/movies/services/downloads/download_task.dart';

/// Local persistence manager for CineStream download tasks.
class DownloadPersistence {
  DownloadPersistence({SharedPreferences? preferences})
      : _prefsFuture = preferences != null
            ? Future.value(preferences)
            : SharedPreferences.getInstance();

  final Future<SharedPreferences> _prefsFuture;

  static const String _keyTasks = 'cinestream_download_tasks_v1';

  /// Loads all saved download tasks.
  Future<List<DownloadTask>> loadTasks() async {
    final prefs = await _prefsFuture;
    final jsonStr = prefs.getString(_keyTasks);
    if (jsonStr == null || jsonStr.isEmpty) return const [];
    try {
      final decoded = jsonDecode(jsonStr);
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map<DownloadTask>(
              (item) => DownloadTask.fromJson(Map<String, dynamic>.from(item)),
            )
            .toList();
      }
    } catch (_) {}
    return const [];
  }

  /// Persists the list of download tasks.
  Future<void> saveTasks(List<DownloadTask> tasks) async {
    final prefs = await _prefsFuture;
    final list = tasks.map((t) => t.toJson()).toList();
    await prefs.setString(_keyTasks, jsonEncode(list));
  }

  /// Clears all stored download tasks records.
  Future<void> clearTasks() async {
    final prefs = await _prefsFuture;
    await prefs.remove(_keyTasks);
  }
}

