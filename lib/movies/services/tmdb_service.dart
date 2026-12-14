import 'package:soundwave/movies/core/config/cinestream_config.dart';
import 'package:soundwave/movies/core/network/api_client.dart';
import 'package:soundwave/movies/core/network/cache_manager.dart';
import 'package:soundwave/movies/data/datasources/tmdb_remote_data_source.dart';
import 'package:soundwave/movies/data/models/genre_model.dart';
import 'package:soundwave/movies/data/models/media_details_model.dart';
import 'package:soundwave/movies/data/models/paginated_movies_model.dart';
import 'package:soundwave/movies/data/models/tv_season_model.dart';
import 'package:soundwave/movies/models/movie.dart';

/// Refactored TMDB Service powered by Dio with caching, pagination, and typed errors.
///
/// Preserves legacy public API (e.g. `trendingMovies()`, `searchMovies()`) for full backward compatibility.
class TmdbService {
  TmdbService({
    ApiClient? apiClient,
    TmdbRemoteDataSource? remoteDataSource,
    TmdbCache? cache,
  })  : _client = apiClient ?? ApiClient(cache: cache),
        _remoteDataSource = remoteDataSource ??
            TmdbRemoteDataSourceImpl(client: apiClient ?? ApiClient(cache: cache));

  static const String apiKey = CineStreamConfig.tmdbApiKey;
  static const String baseUrl = CineStreamConfig.tmdbBaseUrl;

  final ApiClient _client;
  final TmdbRemoteDataSource _remoteDataSource;

  ApiClient get apiClient => _client;
  TmdbRemoteDataSource get remoteDataSource => _remoteDataSource;

  /// Fetches trending movies (returns legacy `List<Movie>` for backward compatibility).
  Future<List<Movie>> trendingMovies({
    int page = 1,
    bool forceRefresh = false,
  }) async {
    final paginated = await _remoteDataSource.getTrendingMovies(
      page: page,
      forceRefresh: forceRefresh,
    );
    return paginated.movies.map(Movie.fromEntity).toList();
  }

  /// Fetches popular movies (returns `List<Movie>`).
  Future<List<Movie>> popularMovies({
    int page = 1,
    bool forceRefresh = false,
  }) async {
    final paginated = await _remoteDataSource.getPopularMovies(
      page: page,
      forceRefresh: forceRefresh,
    );
    return paginated.movies.map(Movie.fromEntity).toList();
  }

  /// Searches movies by query string (returns legacy `List<Movie>` for backward compatibility).
  Future<List<Movie>> searchMovies(
    String query, {
    int page = 1,
    bool forceRefresh = false,
  }) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) {
      return trendingMovies(page: page, forceRefresh: forceRefresh);
    }
    final paginated = await _remoteDataSource.searchMovies(
      cleanQuery,
      page: page,
      forceRefresh: forceRefresh,
    );
    return paginated.movies.map(Movie.fromEntity).toList();
  }

  /// Fetches trending movies with full pagination metadata.
  Future<PaginatedMoviesModel> getTrendingPaginated({
    int page = 1,
    bool forceRefresh = false,
  }) {
    return _remoteDataSource.getTrendingMovies(
      page: page,
      forceRefresh: forceRefresh,
    );
  }

  /// Fetches popular movies with full pagination metadata.
  Future<PaginatedMoviesModel> getPopularPaginated({
    int page = 1,
    bool forceRefresh = false,
  }) {
    return _remoteDataSource.getPopularMovies(
      page: page,
      forceRefresh: forceRefresh,
    );
  }

  /// Fetches top-rated movies with pagination.
  Future<PaginatedMoviesModel> getTopRatedMovies({
    int page = 1,
    bool forceRefresh = false,
  }) {
    return _remoteDataSource.getTopRatedMovies(
      page: page,
      forceRefresh: forceRefresh,
    );
  }

  /// Fetches now playing movies with pagination.
  Future<PaginatedMoviesModel> getNowPlayingMovies({
    int page = 1,
    bool forceRefresh = false,
  }) {
    return _remoteDataSource.getNowPlayingMovies(
      page: page,
      forceRefresh: forceRefresh,
    );
  }

  /// Fetches upcoming movies with pagination.
  Future<PaginatedMoviesModel> getUpcomingMovies({
    int page = 1,
    bool forceRefresh = false,
  }) {
    return _remoteDataSource.getUpcomingMovies(
      page: page,
      forceRefresh: forceRefresh,
    );
  }

  /// Searches movies with full pagination metadata.
  Future<PaginatedMoviesModel> searchPaginated(
    String query, {
    int page = 1,
    bool forceRefresh = false,
  }) {
    return _remoteDataSource.searchMovies(
      query,
      page: page,
      forceRefresh: forceRefresh,
    );
  }

  /// Fetches detailed information for a movie.
  Future<MediaDetailsModel> getMovieDetails(
    int movieId, {
    bool forceRefresh = false,
  }) {
    return _remoteDataSource.getMovieDetails(
      movieId,
      forceRefresh: forceRefresh,
    );
  }

  // --- TV Shows ---

  Future<PaginatedMoviesModel> getTrendingTv({
    int page = 1,
    bool forceRefresh = false,
  }) {
    return _remoteDataSource.getTrendingTv(
      page: page,
      forceRefresh: forceRefresh,
    );
  }

  Future<PaginatedMoviesModel> getPopularTv({
    int page = 1,
    bool forceRefresh = false,
  }) {
    return _remoteDataSource.getPopularTv(
      page: page,
      forceRefresh: forceRefresh,
    );
  }

  Future<PaginatedMoviesModel> getTopRatedTv({
    int page = 1,
    bool forceRefresh = false,
  }) {
    return _remoteDataSource.getTopRatedTv(
      page: page,
      forceRefresh: forceRefresh,
    );
  }

  Future<MediaDetailsModel> getTvDetails(
    int tvId, {
    bool forceRefresh = false,
  }) {
    return _remoteDataSource.getTvDetails(
      tvId,
      forceRefresh: forceRefresh,
    );
  }

  Future<TvSeasonModel> getTvSeasonDetails(
    int tvId,
    int seasonNumber, {
    bool forceRefresh = false,
  }) {
    return _remoteDataSource.getTvSeasonDetails(
      tvId,
      seasonNumber,
      forceRefresh: forceRefresh,
    );
  }

  // --- Genres & Discover ---

  Future<List<GenreModel>> getMovieGenres({bool forceRefresh = false}) {
    return _remoteDataSource.getMovieGenres(forceRefresh: forceRefresh);
  }

  Future<List<GenreModel>> getTvGenres({bool forceRefresh = false}) {
    return _remoteDataSource.getTvGenres(forceRefresh: forceRefresh);
  }

  Future<PaginatedMoviesModel> discoverMoviesByGenre(
    int genreId, {
    int page = 1,
    bool forceRefresh = false,
  }) {
    return _remoteDataSource.discoverMoviesByGenre(
      genreId,
      page: page,
      forceRefresh: forceRefresh,
    );
  }

  Future<PaginatedMoviesModel> discoverTvByGenre(
    int genreId, {
    int page = 1,
    bool forceRefresh = false,
  }) {
    return _remoteDataSource.discoverTvByGenre(
      genreId,
      page: page,
      forceRefresh: forceRefresh,
    );
  }

  // --- Search Multi & TV ---

  Future<PaginatedMoviesModel> searchTv(
    String query, {
    int page = 1,
    bool forceRefresh = false,
  }) {
    return _remoteDataSource.searchTv(
      query,
      page: page,
      forceRefresh: forceRefresh,
    );
  }

  Future<PaginatedMoviesModel> searchMulti(
    String query, {
    int page = 1,
    bool forceRefresh = false,
  }) {
    return _remoteDataSource.searchMulti(
      query,
      page: page,
      forceRefresh: forceRefresh,
    );
  }

  Future<MediaDetailsModel> getMediaDetails(
    int id, {
    required String mediaType,
    bool forceRefresh = false,
  }) {
    if (mediaType == 'tv') {
      return getTvDetails(id, forceRefresh: forceRefresh);
    }
    return getMovieDetails(id, forceRefresh: forceRefresh);
  }

  void dispose() {
    _client.dispose();
  }
}
