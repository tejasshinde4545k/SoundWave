/// Domain entity representing an actor or crew member in a movie or TV show.
class CastMember {
  const CastMember({
    required this.id,
    required this.name,
    required this.character,
    this.profilePath,
    this.order,
  });

  final int id;
  final String name;
  final String character;
  final String? profilePath;
  final int? order;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CastMember &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          character == other.character;

  @override
  int get hashCode => Object.hash(id, character);
}

