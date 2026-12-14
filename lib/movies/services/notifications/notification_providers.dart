import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soundwave/movies/presentation/providers/cinestream_providers.dart';
import 'package:soundwave/movies/services/notifications/notification_model.dart';
import 'package:soundwave/movies/services/notifications/notification_service.dart';

final notificationServiceProvider = Provider<CineStreamNotificationService>((ref) {
  return CineStreamNotificationService()..initialize();
});

class NotificationHistoryNotifier extends Notifier<List<CineNotificationItem>> {
  @override
  List<CineNotificationItem> build() {
    final active = ref.watch(activeProfileProvider);
    _loadHistory(active.id);
    return const [];
  }

  Future<void> _loadHistory(String profileId) async {
    final service = ref.read(notificationServiceProvider);
    final history = await service.getHistory(profileId);
    state = history;
  }

  Future<void> clearHistory() async {
    final active = ref.read(activeProfileProvider);
    final service = ref.read(notificationServiceProvider);
    await service.clearHistory(active.id);
    state = const [];
  }
}

final notificationHistoryProvider =
    NotifierProvider<NotificationHistoryNotifier, List<CineNotificationItem>>(
  NotificationHistoryNotifier.new,
);

class NotificationSettingsNotifier extends Notifier<Map<String, dynamic>> {
  @override
  Map<String, dynamic> build() {
    _load();
    return {
      'enabled': true,
      'newReleases': true,
      'watchlistReminders': true,
      'continueWatchingReminders': true,
      'hour': 19,
      'minute': 0,
    };
  }

  Future<void> _load() async {
    final storage = ref.read(cineStreamStorageServiceProvider);
    final settings = await storage.getNotificationSettings();
    state = settings;
  }

  Future<void> toggleCategory(String key) async {
    final updated = Map<String, dynamic>.from(state);
    updated[key] = !(updated[key] as bool? ?? false);
    state = updated;
    final storage = ref.read(cineStreamStorageServiceProvider);
    await storage.saveNotificationSettings(updated);
  }

  Future<void> setEnabled(bool enabled) async {
    final updated = Map<String, dynamic>.from(state);
    updated['enabled'] = enabled;
    state = updated;
    final storage = ref.read(cineStreamStorageServiceProvider);
    await storage.saveNotificationSettings(updated);
  }
}

final notificationSettingsProvider =
    NotifierProvider<NotificationSettingsNotifier, Map<String, dynamic>>(
  NotificationSettingsNotifier.new,
);
