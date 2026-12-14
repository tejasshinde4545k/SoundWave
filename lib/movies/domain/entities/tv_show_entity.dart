import 'package:soundwave/movies/domain/entities/genre_entity.dart';
import 'package:soundwave/movies/domain/entities/tv_season_entity.dart';

/// Domain entity representing a complete TV Show.
class TvShowEntity {
  const TvShowEntity({
    required this.id,
    required this.name,
    required this.overview,
    this.posterPath,
    this.backdropPath,
    required this.firstAirDate,
    required this.rating,
    this.genres = const [],
    this.seasons = const [],
    this.numberOfEpisodes = 0,
    this.numberOfSeasons = 0,
    this.status,
    this.episodeRunTime = const [],
    this.adult = false,
  });

  final int id;
  final String name;
  final String overview;
  final String? posterPath;
  final String? backdropPath;
  final String firstAirDate;
  final double rating;
  final List<GenreEntity> genres;
  final List<TvSeasonEntity> seasons;
  final int numberOfEpisodes;
  final int numberOfSeasons;
  final String? status;
  final List<int> episodeRunTime;
  final bool adult;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TvShowEntity &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

