import 'package:soundwave/movies/domain/entities/movie_entity.dart';

/// Data model representing a movie or TV show with JSON serialization.
class MovieModel extends MovieEntity {
  const MovieModel({
    required super.id,
    required super.title,
    required super.overview,
    super.posterPath,
    super.backdropPath,
    required super.releaseDate,
    required super.rating,
    super.genreIds = const [],
    super.popularity,
    super.voteCount,
    super.adult = false,
    super.mediaType = 'movie',
  });

  factory MovieModel.fromEntity(MovieEntity entity) {
    return MovieModel(
      id: entity.id,
      title: entity.title,
      overview: entity.overview,
      posterPath: entity.posterPath,
      backdropPath: entity.backdropPath,
      releaseDate: entity.releaseDate,
      rating: entity.rating,
      genreIds: entity.genreIds,
      popularity: entity.popularity,
      voteCount: entity.voteCount,
      adult: entity.adult,
      mediaType: entity.mediaType,
    );
  }

  factory MovieModel.fromJson(Map<String, dynamic> json) {
    final isTv = json['media_type'] == 'tv' || json['first_air_date'] != null;
    return MovieModel(
      id: json['id'] as int? ?? 0,
      title: (json['title'] ?? json['name'] ?? 'Untitled').toString(),
      overview: (json['overview'] ?? '').toString(),
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      releaseDate: (json['release_date'] ?? json['first_air_date'] ?? '').toString(),
      rating: (json['vote_average'] as num?)?.toDouble() ?? 0.0,
      genreIds: (json['genre_ids'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const [],
      popularity: (json['popularity'] as num?)?.toDouble(),
      voteCount: (json['vote_count'] as num?)?.toInt(),
      adult: json['adult'] as bool? ?? false,
      mediaType: (json['media_type'] ?? (isTv ? 'tv' : 'movie')).toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'overview': overview,
      'poster_path': posterPath,
      'backdrop_path': backdropPath,
      'release_date': releaseDate,
      'vote_average': rating,
      'genre_ids': genreIds,
      'popularity': popularity,
      'vote_count': voteCount,
      'adult': adult,
      'media_type': mediaType,
    };
  }
}
