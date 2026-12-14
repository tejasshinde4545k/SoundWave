/// Domain entity representing a movie or TV show in CineStream.
class MovieEntity {
  const MovieEntity({
    required this.id,
    required this.title,
    required this.overview,
    this.posterPath,
    this.backdropPath,
    required this.releaseDate,
    required this.rating,
    this.genreIds = const [],
    this.popularity,
    this.voteCount,
    this.adult = false,
    this.mediaType = 'movie',
  });

  final int id;
  final String title;
  final String overview;
  final String? posterPath;
  final String? backdropPath;
  final String releaseDate;
  final double rating;
  final List<int> genreIds;
  final double? popularity;
  final int? voteCount;
  final bool adult;
  final String mediaType; // 'movie' or 'tv'

  bool get isTv => mediaType == 'tv';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MovieEntity &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          mediaType == other.mediaType;

  @override
  int get hashCode => Object.hash(id, mediaType);

  @override
  String toString() => 'MovieEntity(id: $id, title: $title, type: $mediaType, rating: $rating)';
}
