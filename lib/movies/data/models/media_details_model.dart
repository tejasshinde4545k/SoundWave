import 'package:soundwave/movies/data/models/genre_model.dart';
import 'package:soundwave/movies/data/models/media_credit_model.dart';
import 'package:soundwave/movies/data/models/media_video_model.dart';
import 'package:soundwave/movies/data/models/movie_model.dart';
import 'package:soundwave/movies/data/models/tv_season_model.dart';
import 'package:soundwave/movies/domain/entities/media_details_entity.dart';

/// Data model for detailed movie or TV metadata.
class MediaDetailsModel extends MediaDetailsEntity {
  const MediaDetailsModel({
    required super.id,
    required super.title,
    required super.overview,
    super.posterPath,
    super.backdropPath,
    required super.releaseDate,
    required super.rating,
    super.runtimeMinutes,
    super.genres = const [],
    super.tagline,
    super.certification,
    super.originalLanguage,
    super.status,
    super.productionCompany,
    super.cast = const [],
    super.videos = const [],
    super.similar = const [],
    super.recommendations = const [],
    super.seasons = const [],
    super.numberOfSeasons,
    super.numberOfEpisodes,
    super.mediaType = 'movie',
    super.adult = false,
  });

  factory MediaDetailsModel.fromJson(Map<String, dynamic> json, {String mediaType = 'movie'}) {
    final isTv = mediaType == 'tv' || json['first_air_date'] != null;

    // Genres
    final rawGenres = json['genres'] as List<dynamic>? ?? [];
    final genres = rawGenres
        .whereType<Map>()
        .map((g) => GenreModel.fromJson(Map<String, dynamic>.from(g)))
        .toList();

    // Cast / Credits
    final creditsData = json['credits'] is Map ? json['credits'] as Map : null;
    final rawCast = creditsData?['cast'] as List<dynamic>? ?? [];
    final cast = rawCast
        .whereType<Map>()
        .take(15)
        .map((c) => CastMemberModel.fromJson(Map<String, dynamic>.from(c)))
        .toList();

    // Videos / Trailers
    final videosData = json['videos'] is Map ? json['videos'] as Map : null;
    final rawVideos = videosData?['results'] as List<dynamic>? ?? [];
    final videos = rawVideos
        .whereType<Map>()
        .map((v) => MediaVideoModel.fromJson(Map<String, dynamic>.from(v)))
        .toList();

    // Similar
    final similarData = json['similar'] is Map ? json['similar'] as Map : null;
    final rawSimilar = similarData?['results'] as List<dynamic>? ?? [];
    final similar = rawSimilar
        .whereType<Map>()
        .take(10)
        .map((m) => MovieModel.fromJson(Map<String, dynamic>.from(m)))
        .toList();

    // Recommendations
    final recData = json['recommendations'] is Map ? json['recommendations'] as Map : null;
    final rawRec = recData?['results'] as List<dynamic>? ?? [];
    final recommendations = rawRec
        .whereType<Map>()
        .take(10)
        .map((m) => MovieModel.fromJson(Map<String, dynamic>.from(m)))
        .toList();

    // Seasons (if TV)
    final rawSeasons = json['seasons'] as List<dynamic>? ?? [];
    final seasons = rawSeasons
        .whereType<Map>()
        .map((s) => TvSeasonModel.fromJson(Map<String, dynamic>.from(s)))
        .toList();

    // Runtime
    int? runtime;
    if (json['runtime'] is num) {
      runtime = (json['runtime'] as num).toInt();
    } else if (json['episode_run_time'] is List && (json['episode_run_time'] as List).isNotEmpty) {
      runtime = ((json['episode_run_time'] as List).first as num?)?.toInt();
    }

    // Production Company
    String? prodCompany;
    final prodCompanies = json['production_companies'] as List<dynamic>? ?? [];
    if (prodCompanies.isNotEmpty && prodCompanies.first is Map) {
      prodCompany = prodCompanies.first['name']?.toString();
    }

    return MediaDetailsModel(
      id: json['id'] as int? ?? 0,
      title: (json['title'] ?? json['name'] ?? 'Untitled').toString(),
      overview: (json['overview'] ?? '').toString(),
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      releaseDate: (json['release_date'] ?? json['first_air_date'] ?? '').toString(),
      rating: (json['vote_average'] as num?)?.toDouble() ?? 0.0,
      runtimeMinutes: runtime,
      genres: genres,
      tagline: json['tagline'] as String?,
      certification: json['certification'] as String?,
      originalLanguage: (json['original_language'] ?? 'en').toString().toUpperCase(),
      status: json['status'] as String?,
      productionCompany: prodCompany,
      cast: cast,
      videos: videos,
      similar: similar,
      recommendations: recommendations,
      seasons: seasons,
      numberOfSeasons: json['number_of_seasons'] as int? ?? seasons.length,
      numberOfEpisodes: json['number_of_episodes'] as int?,
      mediaType: isTv ? 'tv' : 'movie',
      adult: json['adult'] as bool? ?? false,
    );
  }
}

