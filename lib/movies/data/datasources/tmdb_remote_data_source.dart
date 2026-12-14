import 'package:soundwave/movies/core/errors/cinestream_exceptions.dart';
import 'package:soundwave/movies/core/network/api_client.dart';
import 'package:soundwave/movies/data/models/genre_model.dart';
import 'package:soundwave/movies/data/models/media_details_model.dart';
import 'package:soundwave/movies/data/models/paginated_movies_model.dart';
import 'package:soundwave/movies/data/models/tv_season_model.dart';

/// Contract for complete TMDB Remote Data Source.
abstract class TmdbRemoteDataSource {
  // Movies
  Future<PaginatedMoviesModel> getTrendingMovies({int page = 1, bool forceRefresh = false});
  Future<PaginatedMoviesModel> getPopularMovies({int page = 1, bool forceRefresh = false});
  Future<PaginatedMoviesModel> getTopRatedMovies({int page = 1, bool forceRefresh = false});
  Future<PaginatedMoviesModel> getNowPlayingMovies({int page = 1, bool forceRefresh = false});
  Future<PaginatedMoviesModel> getUpcomingMovies({int page = 1, bool forceRefresh = false});
  Future<MediaDetailsModel> getMovieDetails(int movieId, {bool forceRefresh = false});

  // TV Shows
  Future<PaginatedMoviesModel> getTrendingTv({int page = 1, bool forceRefresh = false});
  Future<PaginatedMoviesModel> getPopularTv({int page = 1, bool forceRefresh = false});
  Future<PaginatedMoviesModel> getTopRatedTv({int page = 1, bool forceRefresh = false});
  Future<MediaDetailsModel> getTvDetails(int tvId, {bool forceRefresh = false});
  Future<TvSeasonModel> getTvSeasonDetails(int tvId, int seasonNumber, {bool forceRefresh = false});

  // Genres & Discover
  Future<List<GenreModel>> getMovieGenres({bool forceRefresh = false});
  Future<List<GenreModel>> getTvGenres({bool forceRefresh = false});
  Future<PaginatedMoviesModel> discoverMoviesByGenre(int genreId, {int page = 1, bool forceRefresh = false});
  Future<PaginatedMoviesModel> discoverTvByGenre(int genreId, {int page = 1, bool forceRefresh = false});

  // Search
  Future<PaginatedMoviesModel> searchMovies(String query, {int page = 1, bool forceRefresh = false});
  Future<PaginatedMoviesModel> searchTv(String query, {int page = 1, bool forceRefresh = false});
  Future<PaginatedMoviesModel> searchMulti(String query, {int page = 1, bool forceRefresh = false});
}

/// Concrete implementation of [TmdbRemoteDataSource] using [ApiClient] with precise TTL caching.
class TmdbRemoteDataSourceImpl implements TmdbRemoteDataSource {
  const TmdbRemoteDataSourceImpl({required this.client});

  final ApiClient client;

  static const Duration _trendingTtl = Duration(minutes: 15);
  static const Duration _popularTtl = Duration(minutes: 30);
  static const Duration _topRatedTtl = Duration(minutes: 60);
  static const Duration _detailsTtl = Duration(minutes: 60);
  static const Duration _genresTtl = Duration(hours: 24);
  static const Duration _searchTtl = Duration(minutes: 5);

  // --- Movies ---

  @override
  Future<PaginatedMoviesModel> getTrendingMovies({
    int page = 1,
    bool forceRefresh = false,
  }) async {
    final response = await client.get(
      '/trending/movie/week',
      queryParameters: {'page': page},
      useCache: !forceRefresh,
      cacheTtl: _trendingTtl,
    );
    if (response is! Map) {
      throw const TmdbParseException('Invalid response format for trending movies.');
    }
    return PaginatedMoviesModel.fromJson(Map<String, dynamic>.from(response));
  }

  @override
  Future<PaginatedMoviesModel> getPopularMovies({
    int page = 1,
    bool forceRefresh = false,
  }) async {
    final response = await client.get(
      '/movie/popular',
      queryParameters: {'page': page},
      useCache: !forceRefresh,
      cacheTtl: _popularTtl,
    );
    if (response is! Map) {
      throw const TmdbParseException('Invalid response format for popular movies.');
    }
    return PaginatedMoviesModel.fromJson(Map<String, dynamic>.from(response));
  }

  @override
  Future<PaginatedMoviesModel> getTopRatedMovies({
    int page = 1,
    bool forceRefresh = false,
  }) async {
    final response = await client.get(
      '/movie/top_rated',
      queryParameters: {'page': page},
      useCache: !forceRefresh,
      cacheTtl: _topRatedTtl,
    );
    if (response is! Map) {
      throw const TmdbParseException('Invalid response format for top rated movies.');
    }
    return PaginatedMoviesModel.fromJson(Map<String, dynamic>.from(response));
  }

  @override
  Future<PaginatedMoviesModel> getNowPlayingMovies({
    int page = 1,
    bool forceRefresh = false,
  }) async {
    final response = await client.get(
      '/movie/now_playing',
      queryParameters: {'page': page},
      useCache: !forceRefresh,
      cacheTtl: _popularTtl,
    );
    if (response is! Map) {
      throw const TmdbParseException('Invalid response format for now playing movies.');
    }
    return PaginatedMoviesModel.fromJson(Map<String, dynamic>.from(response));
  }

  @override
  Future<PaginatedMoviesModel> getUpcomingMovies({
    int page = 1,
    bool forceRefresh = false,
  }) async {
    final response = await client.get(
      '/movie/upcoming',
      queryParameters: {'page': page},
      useCache: !forceRefresh,
      cacheTtl: _popularTtl,
    );
    if (response is! Map) {
      throw const TmdbParseException('Invalid response format for upcoming movies.');
    }
    return PaginatedMoviesModel.fromJson(Map<String, dynamic>.from(response));
  }

  @override
  Future<MediaDetailsModel> getMovieDetails(
    int movieId, {
    bool forceRefresh = false,
  }) async {
    final response = await client.get(
      '/movie/$movieId',
      queryParameters: {
        'append_to_response': 'credits,videos,similar,recommendations',
      },
      useCache: !forceRefresh,
      cacheTtl: _detailsTtl,
    );
    if (response is! Map) {
      throw const TmdbParseException('Invalid response format for movie details.');
    }
    return MediaDetailsModel.fromJson(Map<String, dynamic>.from(response));
  }

  // --- TV Shows ---

  @override
  Future<PaginatedMoviesModel> getTrendingTv({
    int page = 1,
    bool forceRefresh = false,
  }) async {
    final response = await client.get(
      '/trending/tv/week',
      queryParameters: {'page': page},
      useCache: !forceRefresh,
      cacheTtl: _trendingTtl,
    );
    if (response is! Map) {
      throw const TmdbParseException('Invalid response format for trending TV.');
    }
    return PaginatedMoviesModel.fromJson(Map<String, dynamic>.from(response));
  }

  @override
  Future<PaginatedMoviesModel> getPopularTv({
    int page = 1,
    bool forceRefresh = false,
  }) async {
    final response = await client.get(
      '/tv/popular',
      queryParameters: {'page': page},
      useCache: !forceRefresh,
      cacheTtl: _popularTtl,
    );
    if (response is! Map) {
      throw const TmdbParseException('Invalid response format for popular TV.');
    }
    return PaginatedMoviesModel.fromJson(Map<String, dynamic>.from(response));
  }

  @override
  Future<PaginatedMoviesModel> getTopRatedTv({
    int page = 1,
    bool forceRefresh = false,
  }) async {
    final response = await client.get(
      '/tv/top_rated',
      queryParameters: {'page': page},
      useCache: !forceRefresh,
      cacheTtl: _topRatedTtl,
    );
    if (response is! Map) {
      throw const TmdbParseException('Invalid response format for top rated TV.');
    }
    return PaginatedMoviesModel.fromJson(Map<String, dynamic>.from(response));
  }

  @override
  Future<MediaDetailsModel> getTvDetails(
    int tvId, {
    bool forceRefresh = false,
  }) async {
    final response = await client.get(
      '/tv/$tvId',
      queryParameters: {
        'append_to_response': 'credits,videos,similar,recommendations',
      },
      useCache: !forceRefresh,
      cacheTtl: _detailsTtl,
    );
    if (response is! Map) {
      throw const TmdbParseException('Invalid response format for TV details.');
    }
    return MediaDetailsModel.fromJson(Map<String, dynamic>.from(response), mediaType: 'tv');
  }

  @override
  Future<TvSeasonModel> getTvSeasonDetails(
    int tvId,
    int seasonNumber, {
    bool forceRefresh = false,
  }) async {
    final response = await client.get(
      '/tv/$tvId/season/$seasonNumber',
      useCache: !forceRefresh,
      cacheTtl: _detailsTtl,
    );
    if (response is! Map) {
      throw const TmdbParseException('Invalid response format for season details.');
    }
    return TvSeasonModel.fromJson(Map<String, dynamic>.from(response));
  }

  // --- Genres & Discover ---

  @override
  Future<List<GenreModel>> getMovieGenres({bool forceRefresh = false}) async {
    final response = await client.get(
      '/genre/movie/list',
      useCache: !forceRefresh,
      cacheTtl: _genresTtl,
    );
    if (response is! Map || response['genres'] is! List) {
      return const [];
    }
    return (response['genres'] as List)
        .whereType<Map>()
        .map((g) => GenreModel.fromJson(Map<String, dynamic>.from(g)))
        .toList();
  }

  @override
  Future<List<GenreModel>> getTvGenres({bool forceRefresh = false}) async {
    final response = await client.get(
      '/genre/tv/list',
      useCache: !forceRefresh,
      cacheTtl: _genresTtl,
    );
    if (response is! Map || response['genres'] is! List) {
      return const [];
    }
    return (response['genres'] as List)
        .whereType<Map>()
        .map((g) => GenreModel.fromJson(Map<String, dynamic>.from(g)))
        .toList();
  }

  @override
  Future<PaginatedMoviesModel> discoverMoviesByGenre(
    int genreId, {
    int page = 1,
    bool forceRefresh = false,
  }) async {
    final response = await client.get(
      '/discover/movie',
      queryParameters: {
        'with_genres': genreId,
        'page': page,
        'sort_by': 'popularity.desc',
      },
      useCache: !forceRefresh,
      cacheTtl: _popularTtl,
    );
    if (response is! Map) {
      throw const TmdbParseException('Invalid response format for genre movies.');
    }
    return PaginatedMoviesModel.fromJson(Map<String, dynamic>.from(response));
  }

  @override
  Future<PaginatedMoviesModel> discoverTvByGenre(
    int genreId, {
    int page = 1,
    bool forceRefresh = false,
  }) async {
    final response = await client.get(
      '/discover/tv',
      queryParameters: {
        'with_genres': genreId,
        'page': page,
        'sort_by': 'popularity.desc',
      },
      useCache: !forceRefresh,
      cacheTtl: _popularTtl,
    );
    if (response is! Map) {
      throw const TmdbParseException('Invalid response format for genre TV.');
    }
    return PaginatedMoviesModel.fromJson(Map<String, dynamic>.from(response));
  }

  // --- Search ---

  @override
  Future<PaginatedMoviesModel> searchMovies(
    String query, {
    int page = 1,
    bool forceRefresh = false,
  }) async {
    final response = await client.get(
      '/search/movie',
      queryParameters: {
        'query': query,
        'page': page,
      },
      useCache: !forceRefresh,
      cacheTtl: _searchTtl,
    );
    if (response is! Map) {
      throw const TmdbParseException('Invalid response format for search results.');
    }
    return PaginatedMoviesModel.fromJson(Map<String, dynamic>.from(response));
  }

  @override
  Future<PaginatedMoviesModel> searchTv(
    String query, {
    int page = 1,
    bool forceRefresh = false,
  }) async {
    final response = await client.get(
      '/search/tv',
      queryParameters: {
        'query': query,
        'page': page,
      },
      useCache: !forceRefresh,
      cacheTtl: _searchTtl,
    );
    if (response is! Map) {
      throw const TmdbParseException('Invalid response format for TV search.');
    }
    return PaginatedMoviesModel.fromJson(Map<String, dynamic>.from(response));
  }

  @override
  Future<PaginatedMoviesModel> searchMulti(
    String query, {
    int page = 1,
    bool forceRefresh = false,
  }) async {
    final response = await client.get(
      '/search/multi',
      queryParameters: {
        'query': query,
        'page': page,
      },
      useCache: !forceRefresh,
      cacheTtl: _searchTtl,
    );
    if (response is! Map) {
      throw const TmdbParseException('Invalid response format for multi search.');
    }
    return PaginatedMoviesModel.fromJson(Map<String, dynamic>.from(response));
  }
}
