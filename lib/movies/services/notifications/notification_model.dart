/// Categories for CineStream local notifications.
enum NotificationCategory {
  newReleases,
  watchlistReminders,
  continueWatching,
  episodeAlerts,
  custom,
}

/// Model representing a local notification record.
class CineNotificationItem {
  const CineNotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.timestamp,
    this.payload,
  });

  factory CineNotificationItem.fromJson(Map<String, dynamic> json) {
    return CineNotificationItem(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String,
      body: json['body'] as String,
      category: NotificationCategory.values.firstWhere(
        (c) => c.name == json['category'],
        orElse: () => NotificationCategory.custom,
      ),
      timestamp: DateTime.parse(json['timestamp'] as String),
      payload: json['payload'] as String?,
    );
  }

  final int id;
  final String title;
  final String body;
  final NotificationCategory category;
  final DateTime timestamp;
  final String? payload;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'category': category.name,
        'timestamp': timestamp.toIso8601String(),
        'payload': payload,
      };
}

