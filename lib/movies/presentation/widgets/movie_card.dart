import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soundwave/movies/core/constants/cinestream_constants.dart';
import 'package:soundwave/movies/core/theme/cinestream_theme.dart';
import 'package:soundwave/movies/core/utils/cinestream_utils.dart';
import 'package:soundwave/movies/domain/entities/movie_entity.dart';
import 'package:soundwave/movies/presentation/providers/cinestream_providers.dart';
import 'package:soundwave/movies/widgets/movie_poster_image.dart';

/// Reusable Movie Card presenting poster, title, rating, year, media type badge, and watchlist toggle.
class MovieCard extends ConsumerWidget {
  const MovieCard({
    required this.movie,
    this.onTap,
    this.showWatchlistButton = true,
    super.key,
  });

  final MovieEntity movie;
  final VoidCallback? onTap;
  final bool showWatchlistButton;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final posterUrl = CineStreamUtils.resolvePosterUrl(movie.posterPath);
    final year = CineStreamUtils.formatReleaseYear(movie.releaseDate);
    final rating = CineStreamUtils.formatRating(movie.rating);
    final isBookmarked = ref.watch(watchlistProvider).any((m) => m.id == movie.id);

    return InkWell(
      onTap: onTap,
      borderRadius: CineStreamConstants.borderRadiusSm,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                MoviePosterImage(
                  imageUrl: posterUrl,
                  borderRadius: CineStreamConstants.borderRadiusSm,
                ),
                // Rating Badge
                Positioned(
                  top: 6,
                  right: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: Colors.white24,
                        width: 0.5,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star, size: 10, color: Colors.amber),
                        const SizedBox(width: 3),
                        Text(
                          rating,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Media Type Badge (TV or Movie)
                Positioned(
                  top: 6,
                  left: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1.5),
                    decoration: BoxDecoration(
                      color: movie.isTv
                          ? const Color(0xFF1E88E5)
                          : CineStreamTheme.primary,
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: Text(
                      movie.isTv ? 'TV' : 'FILM',
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                // Watchlist toggle button
                if (showWatchlistButton)
                  Positioned(
                    bottom: 4,
                    right: 4,
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          ref.read(watchlistProvider.notifier).toggleWatchlist(movie);
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.7),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                            size: 16,
                            color: isBookmarked
                                ? CineStreamTheme.primary
                                : Colors.white70,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: CineStreamConstants.spacing6),
          Text(
            movie.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: CineStreamTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            year,
            style: const TextStyle(
              fontSize: 11,
              color: CineStreamTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
