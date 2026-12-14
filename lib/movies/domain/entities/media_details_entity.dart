import 'package:soundwave/movies/domain/entities/genre_entity.dart';
import 'package:soundwave/movies/domain/entities/media_credit.dart';
import 'package:soundwave/movies/domain/entities/media_video.dart';
import 'package:soundwave/movies/domain/entities/movie_entity.dart';
import 'package:soundwave/movies/domain/entities/tv_season_entity.dart';

/// Unified detailed metadata for a Movie or TV Show.
class MediaDetailsEntity {
  const MediaDetailsEntity({
    required this.id,
    required this.title,
    required this.overview,
    this.posterPath,
    this.backdropPath,
    required this.releaseDate,
    required this.rating,
    this.runtimeMinutes,
    this.genres = const [],
    this.tagline,
    this.certification,
    this.originalLanguage,
    this.status,
    this.productionCompany,
    this.cast = const [],
    this.videos = const [],
    this.similar = const [],
    this.recommendations = const [],
    this.seasons = const [],
    this.numberOfSeasons,
    this.numberOfEpisodes,
    this.mediaType = 'movie',
    this.adult = false,
  });

  final int id;
  final String title;
  final String overview;
  final String? posterPath;
  final String? backdropPath;
  final String releaseDate;
  final double rating;
  final int? runtimeMinutes;
  final List<GenreEntity> genres;
  final String? tagline;
  final String? certification;
  final String? originalLanguage;
  final String? status;
  final String? productionCompany;
  final List<CastMember> cast;
  final List<MediaVideo> videos;
  final List<MovieEntity> similar;
  final List<MovieEntity> recommendations;
  final List<TvSeasonEntity> seasons;
  final int? numberOfSeasons;
  final int? numberOfEpisodes;
  final String mediaType;
  final bool adult;

  bool get isTv => mediaType == 'tv';

  MediaVideo? get trailerVideo {
    for (final v in videos) {
      if (v.type.toLowerCase() == 'trailer' && v.isYouTube && v.key.isNotEmpty) {
        return v;
      }
    }
    for (final v in videos) {
      if (v.isYouTube && v.key.isNotEmpty) {
        return v;
      }
    }
    return null;
  }

  MovieEntity toMovieEntity() => MovieEntity(
        id: id,
        title: title,
        overview: overview,
        posterPath: posterPath,
        backdropPath: backdropPath,
        releaseDate: releaseDate,
        rating: rating,
        genreIds: genres.map((g) => g.id).toList(),
        adult: adult,
        mediaType: mediaType,
      );
}
