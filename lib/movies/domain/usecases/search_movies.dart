import 'package:soundwave/movies/domain/entities/paginated_movies.dart';
import 'package:soundwave/movies/domain/repositories/movie_repository.dart';

/// Use case for searching movies by query string.
class SearchMoviesUseCase {
  const SearchMoviesUseCase(this._repository);

  final MovieRepository _repository;

  Future<PaginatedMovies> call(String query, {int page = 1, bool forceRefresh = false}) {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) {
      return _repository.getTrendingMovies(page: page, forceRefresh: forceRefresh);
    }
    return _repository.searchMovies(cleanQuery, page: page, forceRefresh: forceRefresh);
  }
}
