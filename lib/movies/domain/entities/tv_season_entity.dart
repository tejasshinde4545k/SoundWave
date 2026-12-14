import 'package:soundwave/movies/domain/entities/tv_episode_entity.dart';

/// Domain entity representing a TV season.
class TvSeasonEntity {
  const TvSeasonEntity({
    required this.id,
    required this.seasonNumber,
    required this.name,
    required this.overview,
    this.posterPath,
    this.airDate,
    this.episodeCount = 0,
    this.episodes = const [],
  });

  final int id;
  final int seasonNumber;
  final String name;
  final String overview;
  final String? posterPath;
  final String? airDate;
  final int episodeCount;
  final List<TvEpisodeEntity> episodes;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TvSeasonEntity &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

