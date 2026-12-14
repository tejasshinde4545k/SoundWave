import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soundwave/movies/core/constants/cinestream_constants.dart';
import 'package:soundwave/movies/core/theme/cinestream_theme.dart';
import 'package:soundwave/movies/domain/entities/movie_entity.dart';
import 'package:soundwave/movies/domain/entities/paginated_movies.dart';
import 'package:soundwave/movies/presentation/widgets/movie_card.dart';

/// Horizontally scrolling content shelf with title, cards, and automatic empty suppression.
class MovieShelf extends StatelessWidget {
  const MovieShelf({
    required this.title,
    this.moviesAsync,
    this.movies,
    this.onMovieTap,
    this.onSeeAllTap,
    super.key,
  });

  final String title;
  final AsyncValue<PaginatedMovies>? moviesAsync;
  final List<MovieEntity>? movies;
  final void Function(MovieEntity movie)? onMovieTap;
  final VoidCallback? onSeeAllTap;

  @override
  Widget build(BuildContext context) {
    if (moviesAsync != null) {
      return moviesAsync!.when(
        data: (paginated) {
          if (paginated.movies.isEmpty) return const SizedBox.shrink();
          return _buildShelfContent(context, paginated.movies);
        },
        loading: _buildLoadingSkeleton,
        error: (_, __) => const SizedBox.shrink(),
      );
    }

    if (movies != null) {
      if (movies!.isEmpty) return const SizedBox.shrink();
      return _buildShelfContent(context, movies!);
    }

    return const SizedBox.shrink();
  }

  Widget _buildShelfContent(BuildContext context, List<MovieEntity> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: CineStreamConstants.spacing16,
            vertical: CineStreamConstants.spacing8,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: -0.2,
                ),
              ),
              if (onSeeAllTap != null)
                InkWell(
                  onTap: onSeeAllTap,
                  child: const Text(
                    'See All',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: CineStreamTheme.primary,
                    ),
                  ),
                ),
            ],
          ),
        ),
        SizedBox(
          height: 210,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(
              horizontal: CineStreamConstants.spacing16,
            ),
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (_, __) =>
                const SizedBox(width: CineStreamConstants.spacing12),
            itemBuilder: (context, index) {
              final movie = items[index];
              return SizedBox(
                width: 125,
                child: MovieCard(
                  movie: movie,
                  onTap: () => onMovieTap?.call(movie),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: CineStreamConstants.spacing12),
      ],
    );
  }

  Widget _buildLoadingSkeleton() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: CineStreamConstants.spacing16,
            vertical: CineStreamConstants.spacing8,
          ),
          child: Container(
            width: 140,
            height: 18,
            decoration: BoxDecoration(
              color: CineStreamTheme.card,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
        SizedBox(
          height: 210,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(
              horizontal: CineStreamConstants.spacing16,
            ),
            scrollDirection: Axis.horizontal,
            itemCount: 5,
            separatorBuilder: (_, __) =>
                const SizedBox(width: CineStreamConstants.spacing12),
            itemBuilder: (_, __) => SizedBox(
              width: 125,
              child: Container(
                decoration: BoxDecoration(
                  color: CineStreamTheme.card,
                  borderRadius: CineStreamConstants.borderRadiusSm,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: CineStreamConstants.spacing12),
      ],
    );
  }
}
