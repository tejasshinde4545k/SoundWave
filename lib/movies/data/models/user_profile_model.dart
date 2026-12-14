import 'package:soundwave/movies/domain/entities/user_profile.dart';

/// Data model for local profile persistence.
class UserProfileModel extends UserProfile {
  const UserProfileModel({
    required super.id,
    required super.name,
    super.avatarIndex = 0,
    super.isKidsMode = false,
    super.preferredGenreIds = const [],
    super.preferredLanguage = 'en',
    super.subtitleLanguage = 'en',
    super.autoplayNext = true,
    super.notificationsEnabled = true,
  });

  factory UserProfileModel.fromEntity(UserProfile entity) {
    return UserProfileModel(
      id: entity.id,
      name: entity.name,
      avatarIndex: entity.avatarIndex,
      isKidsMode: entity.isKidsMode,
      preferredGenreIds: entity.preferredGenreIds,
      preferredLanguage: entity.preferredLanguage,
      subtitleLanguage: entity.subtitleLanguage,
      autoplayNext: entity.autoplayNext,
      notificationsEnabled: entity.notificationsEnabled,
    );
  }

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    final rawGenres = json['preferredGenreIds'] as List<dynamic>? ?? [];
    final preferredGenres = rawGenres.whereType<num>().map((n) => n.toInt()).toList();

    return UserProfileModel(
      id: (json['id'] ?? 'default').toString(),
      name: (json['name'] ?? 'Viewer').toString(),
      avatarIndex: (json['avatarIndex'] as num?)?.toInt() ?? 0,
      isKidsMode: json['isKidsMode'] as bool? ?? false,
      preferredGenreIds: preferredGenres,
      preferredLanguage: (json['preferredLanguage'] ?? 'en').toString(),
      subtitleLanguage: (json['subtitleLanguage'] ?? 'en').toString(),
      autoplayNext: json['autoplayNext'] as bool? ?? true,
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'avatarIndex': avatarIndex,
      'isKidsMode': isKidsMode,
      'preferredGenreIds': preferredGenreIds,
      'preferredLanguage': preferredLanguage,
      'subtitleLanguage': subtitleLanguage,
      'autoplayNext': autoplayNext,
      'notificationsEnabled': notificationsEnabled,
    };
  }
}
