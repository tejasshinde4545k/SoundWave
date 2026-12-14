import 'package:soundwave/movies/data/datasources/tmdb_remote_data_source.dart';
import 'package:soundwave/movies/domain/entities/genre_entity.dart';
import 'package:soundwave/movies/domain/entities/media_details_entity.dart';
import 'package:soundwave/movies/domain/entities/movie_entity.dart';
import 'package:soundwave/movies/domain/entities/paginated_movies.dart';
import 'package:soundwave/movies/domain/entities/tv_season_entity.dart';
import 'package:soundwave/movies/domain/repositories/movie_repository.dart';

/// Concrete implementation of [MovieRepository].
class MovieRepositoryImpl implements MovieRepository {
  const MovieRepositoryImpl({required this.remoteDataSource});

  final TmdbRemoteDataSource remoteDataSource;

  // --- Movies ---

  @override
  Future<PaginatedMovies> getTrendingMovies({
    int page = 1,
    bool forceRefresh = false,
  }) {
    return remoteDataSource.getTrendingMovies(
      page: page,
      forceRefresh: forceRefresh,
    );
  }

  @override
  Future<PaginatedMovies> getPopularMovies({
    int page = 1,
    bool forceRefresh = false,
  }) {
    return remoteDataSource.getPopularMovies(
      page: page,
      forceRefresh: forceRefresh,
    );
  }

  @override
  Future<PaginatedMovies> getTopRatedMovies({
    int page = 1,
    bool forceRefresh = false,
  }) {
    return remoteDataSource.getTopRatedMovies(
      page: page,
      forceRefresh: forceRefresh,
    );
  }

  @override
  Future<PaginatedMovies> getNowPlayingMovies({
    int page = 1,
    bool forceRefresh = false,
  }) {
    return remoteDataSource.getNowPlayingMovies(
      page: page,
      forceRefresh: forceRefresh,
    );
  }

  @override
  Future<PaginatedMovies> getUpcomingMovies({
    int page = 1,
    bool forceRefresh = false,
  }) {
    return remoteDataSource.getUpcomingMovies(
      page: page,
      forceRefresh: forceRefresh,
    );
  }

  @override
  Future<MovieEntity> getMovieDetails(
    int movieId, {
    bool forceRefresh = false,
  }) async {
    final details = await remoteDataSource.getMovieDetails(
      movieId,
      forceRefresh: forceRefresh,
    );
    return details.toMovieEntity();
  }

  // --- TV Shows ---

  @override
  Future<PaginatedMovies> getTrendingTv({
    int page = 1,
    bool forceRefresh = false,
  }) {
    return remoteDataSource.getTrendingTv(
      page: page,
      forceRefresh: forceRefresh,
    );
  }

  @override
  Future<PaginatedMovies> getPopularTv({
    int page = 1,
    bool forceRefresh = false,
  }) {
    return remoteDataSource.getPopularTv(
      page: page,
      forceRefresh: forceRefresh,
    );
  }

  @override
  Future<PaginatedMovies> getTopRatedTv({
    int page = 1,
    bool forceRefresh = false,
  }) {
    return remoteDataSource.getTopRatedTv(
      page: page,
      forceRefresh: forceRefresh,
    );
  }

  @override
  Future<MediaDetailsEntity> getTvDetails(
    int tvId, {
    bool forceRefresh = false,
  }) {
    return remoteDataSource.getTvDetails(
      tvId,
      forceRefresh: forceRefresh,
    );
  }

  @override
  Future<TvSeasonEntity> getTvSeasonDetails(
    int tvId,
    int seasonNumber, {
    bool forceRefresh = false,
  }) {
    return remoteDataSource.getTvSeasonDetails(
      tvId,
      seasonNumber,
      forceRefresh: forceRefresh,
    );
  }

  // --- Genres & Discover ---

  @override
  Future<List<GenreEntity>> getMovieGenres({bool forceRefresh = false}) {
    return remoteDataSource.getMovieGenres(forceRefresh: forceRefresh);
  }

  @override
  Future<List<GenreEntity>> getTvGenres({bool forceRefresh = false}) {
    return remoteDataSource.getTvGenres(forceRefresh: forceRefresh);
  }

  @override
  Future<PaginatedMovies> discoverMoviesByGenre(
    int genreId, {
    int page = 1,
    bool forceRefresh = false,
  }) {
    return remoteDataSource.discoverMoviesByGenre(
      genreId,
      page: page,
      forceRefresh: forceRefresh,
    );
  }

  @override
  Future<PaginatedMovies> discoverTvByGenre(
    int genreId, {
    int page = 1,
    bool forceRefresh = false,
  }) {
    return remoteDataSource.discoverTvByGenre(
      genreId,
      page: page,
      forceRefresh: forceRefresh,
    );
  }

  // --- Search ---

  @override
  Future<PaginatedMovies> searchMovies(
    String query, {
    int page = 1,
    bool forceRefresh = false,
  }) {
    return remoteDataSource.searchMovies(
      query,
      page: page,
      forceRefresh: forceRefresh,
    );
  }

  @override
  Future<PaginatedMovies> searchTv(
    String query, {
    int page = 1,
    bool forceRefresh = false,
  }) {
    return remoteDataSource.searchTv(
      query,
      page: page,
      forceRefresh: forceRefresh,
    );
  }

  @override
  Future<PaginatedMovies> searchMulti(
    String query, {
    int page = 1,
    bool forceRefresh = false,
  }) {
    return remoteDataSource.searchMulti(
      query,
      page: page,
      forceRefresh: forceRefresh,
    );
  }

  // --- Unified Details ---

  @override
  Future<MediaDetailsEntity> getMediaDetails(
    int id, {
    required String mediaType,
    bool forceRefresh = false,
  }) {
    if (mediaType == 'tv') {
      return getTvDetails(id, forceRefresh: forceRefresh);
    }
    return remoteDataSource.getMovieDetails(id, forceRefresh: forceRefresh);
  }
}
