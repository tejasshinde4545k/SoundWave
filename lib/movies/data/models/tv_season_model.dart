import 'package:soundwave/movies/data/models/tv_episode_model.dart';
import 'package:soundwave/movies/domain/entities/tv_season_entity.dart';

/// Data model for TV season.
class TvSeasonModel extends TvSeasonEntity {
  const TvSeasonModel({
    required super.id,
    required super.seasonNumber,
    required super.name,
    required super.overview,
    super.posterPath,
    super.airDate,
    super.episodeCount = 0,
    super.episodes = const [],
  });

  factory TvSeasonModel.fromJson(Map<String, dynamic> json) {
    final rawEpisodes = json['episodes'] as List<dynamic>? ?? [];
    final episodes = rawEpisodes
        .whereType<Map>()
        .map((e) => TvEpisodeModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    return TvSeasonModel(
      id: json['id'] as int? ?? 0,
      seasonNumber: json['season_number'] as int? ?? 1,
      name: (json['name'] ?? 'Season').toString(),
      overview: (json['overview'] ?? '').toString(),
      posterPath: json['poster_path'] as String?,
      airDate: json['air_date'] as String?,
      episodeCount: json['episode_count'] as int? ?? episodes.length,
      episodes: episodes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'season_number': seasonNumber,
      'name': name,
      'overview': overview,
      'poster_path': posterPath,
      'air_date': airDate,
      'episode_count': episodeCount,
      'episodes': episodes
          .map((e) => TvEpisodeModel(
                id: e.id,
                episodeNumber: e.episodeNumber,
                seasonNumber: e.seasonNumber,
                name: e.name,
                overview: e.overview,
                stillPath: e.stillPath,
                airDate: e.airDate,
                voteAverage: e.voteAverage,
                runtimeMinutes: e.runtimeMinutes,
              ).toJson())
          .toList(),
    };
  }
}

