/// Domain entity representing a movie or TV genre.
class GenreEntity {
  const GenreEntity({
    required this.id,
    required this.name,
  });

  final int id;
  final String name;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GenreEntity &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'GenreEntity(id: $id, name: $name)';
}

