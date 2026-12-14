import 'package:soundwave/movies/data/models/movie_model.dart';
import 'package:soundwave/movies/domain/entities/paginated_movies.dart';

/// Data model for paginated TMDB API response.
class PaginatedMoviesModel extends PaginatedMovies {
  const PaginatedMoviesModel({
    required super.page,
    required super.totalPages,
    required super.totalResults,
    required super.movies,
  });

  factory PaginatedMoviesModel.fromJson(Map<String, dynamic> json) {
    final rawResults = json['results'] as List<dynamic>? ?? [];
    final movies = rawResults
        .whereType<Map>()
        .map((item) => MovieModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();

    return PaginatedMoviesModel(
      page: json['page'] as int? ?? 1,
      totalPages: json['total_pages'] as int? ?? 1,
      totalResults: json['total_results'] as int? ?? movies.length,
      movies: movies,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'page': page,
      'total_pages': totalPages,
      'total_results': totalResults,
      'results': movies.map((m) => MovieModel.fromEntity(m).toJson()).toList(),
    };
  }
}
