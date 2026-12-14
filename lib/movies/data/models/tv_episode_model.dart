import 'package:soundwave/movies/domain/entities/tv_episode_entity.dart';

/// Data model for TV episode.
class TvEpisodeModel extends TvEpisodeEntity {
  const TvEpisodeModel({
    required super.id,
    required super.episodeNumber,
    required super.seasonNumber,
    required super.name,
    required super.overview,
    super.stillPath,
    super.airDate,
    super.voteAverage = 0.0,
    super.runtimeMinutes,
  });

  factory TvEpisodeModel.fromJson(Map<String, dynamic> json) {
    return TvEpisodeModel(
      id: json['id'] as int? ?? 0,
      episodeNumber: json['episode_number'] as int? ?? 1,
      seasonNumber: json['season_number'] as int? ?? 1,
      name: (json['name'] ?? 'Episode').toString(),
      overview: (json['overview'] ?? '').toString(),
      stillPath: json['still_path'] as String?,
      airDate: json['air_date'] as String?,
      voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0.0,
      runtimeMinutes: (json['runtime'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'episode_number': episodeNumber,
      'season_number': seasonNumber,
      'name': name,
      'overview': overview,
      'still_path': stillPath,
      'air_date': airDate,
      'vote_average': voteAverage,
      'runtime': runtimeMinutes,
    };
  }
}

