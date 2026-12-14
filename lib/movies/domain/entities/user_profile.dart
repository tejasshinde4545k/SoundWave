/// Domain entity representing a local user profile in CineStream.
class UserProfile {
  const UserProfile({
    required this.id,
    required this.name,
    this.avatarIndex = 0,
    this.isKidsMode = false,
    this.preferredGenreIds = const [],
    this.preferredLanguage = 'en',
    this.subtitleLanguage = 'en',
    this.autoplayNext = true,
    this.notificationsEnabled = true,
  });

  final String id;
  final String name;
  final int avatarIndex;
  final bool isKidsMode;
  final List<int> preferredGenreIds;
  final String preferredLanguage;
  final String subtitleLanguage;
  final bool autoplayNext;
  final bool notificationsEnabled;

  UserProfile copyWith({
    String? id,
    String? name,
    int? avatarIndex,
    bool? isKidsMode,
    List<int>? preferredGenreIds,
    String? preferredLanguage,
    String? subtitleLanguage,
    bool? autoplayNext,
    bool? notificationsEnabled,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      avatarIndex: avatarIndex ?? this.avatarIndex,
      isKidsMode: isKidsMode ?? this.isKidsMode,
      preferredGenreIds: preferredGenreIds ?? this.preferredGenreIds,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      subtitleLanguage: subtitleLanguage ?? this.subtitleLanguage,
      autoplayNext: autoplayNext ?? this.autoplayNext,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserProfile &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'UserProfile(id: $id, name: $name, kids: $isKidsMode, genres: $preferredGenreIds)';
}
