import 'package:soundwave/movies/domain/entities/paginated_movies.dart';
import 'package:soundwave/movies/domain/repositories/movie_repository.dart';

/// Use case for fetching popular movies from the repository.
class GetPopularMoviesUseCase {
  const GetPopularMoviesUseCase(this._repository);

  final MovieRepository _repository;

  Future<PaginatedMovies> call({int page = 1, bool forceRefresh = false}) {
    return _repository.getPopularMovies(page: page, forceRefresh: forceRefresh);
  }
}
