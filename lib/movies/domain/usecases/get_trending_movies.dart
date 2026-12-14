import 'package:soundwave/movies/domain/entities/paginated_movies.dart';
import 'package:soundwave/movies/domain/repositories/movie_repository.dart';

/// Use case for fetching trending movies from the repository.
class GetTrendingMoviesUseCase {
  const GetTrendingMoviesUseCase(this._repository);

  final MovieRepository _repository;

  Future<PaginatedMovies> call({int page = 1, bool forceRefresh = false}) {
    return _repository.getTrendingMovies(page: page, forceRefresh: forceRefresh);
  }
}
