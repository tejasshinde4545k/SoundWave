import 'package:soundwave/movies/domain/entities/movie_entity.dart';

/// Represents a paginated list of movies.
class PaginatedMovies {
  const PaginatedMovies({
    required this.page,
    required this.totalPages,
    required this.totalResults,
    required this.movies,
  });

  final int page;
  final int totalPages;
  final int totalResults;
  final List<MovieEntity> movies;

  bool get hasMore => page < totalPages;
}
