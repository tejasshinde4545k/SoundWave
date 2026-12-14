import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:soundwave/movies/services/notifications/notification_model.dart';

/// Local notification service managing permissions, schedules, and history without Firebase.
class CineStreamNotificationService {
  CineStreamNotificationService({
    FlutterLocalNotificationsPlugin? plugin,
    SharedPreferences? preferences,
  })  : _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
        _prefsFuture = preferences != null
            ? Future.value(preferences)
            : SharedPreferences.getInstance();

  final FlutterLocalNotificationsPlugin _plugin;
  final Future<SharedPreferences> _prefsFuture;

  static const String _keyHistory = 'cinestream_notification_history_';
  static const String _keyPermissionPrompted = 'cinestream_notif_prompted';

  bool _isInitialized = false;

  /// Initializes the local notification plugin with platform configurations.
  Future<void> initialize() async {
    if (_isInitialized) return;

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
    );

    try {
      await _plugin.initialize(
        settings: initSettings,
        onDidReceiveNotificationResponse: (response) {
          if (kDebugMode) {
            debugPrint('[CineStream Notification] Tapped: ${response.payload}');
          }
        },
      );
      _isInitialized = true;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[CineStream Notification] Init fallback: $e');
      }
    }
  }

  /// Requests notification permissions only once, respecting Android 13+ and iOS rules.
  Future<bool> requestPermissions() async {
    final prefs = await _prefsFuture;
    final alreadyPrompted = prefs.getBool(_keyPermissionPrompted) ?? false;
    if (alreadyPrompted) {
      // Don't repeatedly prompt
      return true;
    }

    await prefs.setBool(_keyPermissionPrompted, true);

    try {
      final androidPlatform = _plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      final granted = await androidPlatform?.requestNotificationsPermission();

      final darwinPlatform = _plugin
          .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
      final iosGranted = await darwinPlatform?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );

      return granted ?? iosGranted ?? true;
    } catch (_) {
      return true;
    }
  }

  /// Dispatches an immediate notification and records history.
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    required NotificationCategory category,
    required String profileId,
    String? payload,
  }) async {
    await initialize();

    const androidDetails = AndroidNotificationDetails(
      'cinestream_general_channel',
      'CineStream Alerts',
      channelDescription: 'CineStream Movie and TV notifications',
      importance: Importance.high,
      priority: Priority.high,
    );

    const darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
    );

    try {
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: notificationDetails,
        payload: payload,
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[CineStream Notification] Show simulated: $e');
      }
    }

    // Record into local profile history
    final record = CineNotificationItem(
      id: id,
      title: title,
      body: body,
      category: category,
      timestamp: DateTime.now(),
      payload: payload,
    );
    await _recordHistory(profileId, record);
  }

  /// Cancels a specific notification by ID.
  Future<void> cancel(int id) async {
    try {
      await _plugin.cancel(id: id);
    } catch (_) {}
  }

  /// Cancels all scheduled and active notifications.
  Future<void> cancelAll() async {
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }

  // --- History Management ---

  Future<List<CineNotificationItem>> getHistory(String profileId) async {
    final prefs = await _prefsFuture;
    final jsonStr = prefs.getString('$_keyHistory$profileId');
    if (jsonStr == null || jsonStr.isEmpty) return const [];
    try {
      final decoded = jsonDecode(jsonStr);
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map<CineNotificationItem>(
              (item) => CineNotificationItem.fromJson(Map<String, dynamic>.from(item)),
            )
            .toList();
      }
    } catch (_) {}
    return const [];
  }

  Future<void> _recordHistory(String profileId, CineNotificationItem item) async {
    final current = await getHistory(profileId);
    final updated = [item, ...current.take(30)];
    final prefs = await _prefsFuture;
    final jsonList = updated.map((e) => e.toJson()).toList();
    await prefs.setString('$_keyHistory$profileId', jsonEncode(jsonList));
  }

  Future<void> clearHistory(String profileId) async {
    final prefs = await _prefsFuture;
    await prefs.remove('$_keyHistory$profileId');
  }
}
