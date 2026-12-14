import 'package:soundwave/movies/domain/entities/genre_entity.dart';
import 'package:soundwave/movies/domain/entities/media_details_entity.dart';
import 'package:soundwave/movies/domain/entities/movie_entity.dart';
import 'package:soundwave/movies/domain/entities/paginated_movies.dart';
import 'package:soundwave/movies/domain/entities/tv_season_entity.dart';

/// Contract for CineStream Media Repository.
abstract class MovieRepository {
  // Movies
  Future<PaginatedMovies> getTrendingMovies({
    int page = 1,
    bool forceRefresh = false,
  });

  Future<PaginatedMovies> getPopularMovies({
    int page = 1,
    bool forceRefresh = false,
  });

  Future<PaginatedMovies> getTopRatedMovies({
    int page = 1,
    bool forceRefresh = false,
  });

  Future<PaginatedMovies> getNowPlayingMovies({
    int page = 1,
    bool forceRefresh = false,
  });

  Future<PaginatedMovies> getUpcomingMovies({
    int page = 1,
    bool forceRefresh = false,
  });

  Future<MovieEntity> getMovieDetails(
    int movieId, {
    bool forceRefresh = false,
  });

  // TV Shows
  Future<PaginatedMovies> getTrendingTv({
    int page = 1,
    bool forceRefresh = false,
  });

  Future<PaginatedMovies> getPopularTv({
    int page = 1,
    bool forceRefresh = false,
  });

  Future<PaginatedMovies> getTopRatedTv({
    int page = 1,
    bool forceRefresh = false,
  });

  Future<MediaDetailsEntity> getTvDetails(
    int tvId, {
    bool forceRefresh = false,
  });

  Future<TvSeasonEntity> getTvSeasonDetails(
    int tvId,
    int seasonNumber, {
    bool forceRefresh = false,
  });

  // Genres & Discover
  Future<List<GenreEntity>> getMovieGenres({bool forceRefresh = false});

  Future<List<GenreEntity>> getTvGenres({bool forceRefresh = false});

  Future<PaginatedMovies> discoverMoviesByGenre(
    int genreId, {
    int page = 1,
    bool forceRefresh = false,
  });

  Future<PaginatedMovies> discoverTvByGenre(
    int genreId, {
    int page = 1,
    bool forceRefresh = false,
  });

  // Search
  Future<PaginatedMovies> searchMovies(
    String query, {
    int page = 1,
    bool forceRefresh = false,
  });

  Future<PaginatedMovies> searchTv(
    String query, {
    int page = 1,
    bool forceRefresh = false,
  });

  Future<PaginatedMovies> searchMulti(
    String query, {
    int page = 1,
    bool forceRefresh = false,
  });

  // Unified Details
  Future<MediaDetailsEntity> getMediaDetails(
    int id, {
    required String mediaType,
    bool forceRefresh = false,
  });
}
