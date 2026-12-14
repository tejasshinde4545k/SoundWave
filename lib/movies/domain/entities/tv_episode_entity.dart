/// Domain entity representing a TV episode.
class TvEpisodeEntity {
  const TvEpisodeEntity({
    required this.id,
    required this.episodeNumber,
    required this.seasonNumber,
    required this.name,
    required this.overview,
    this.stillPath,
    this.airDate,
    this.voteAverage = 0.0,
    this.runtimeMinutes,
  });

  final int id;
  final int episodeNumber;
  final int seasonNumber;
  final String name;
  final String overview;
  final String? stillPath;
  final String? airDate;
  final double voteAverage;
  final int? runtimeMinutes;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TvEpisodeEntity &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

