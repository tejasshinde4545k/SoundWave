import 'dart:async';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soundwave/movies/core/constants/cinestream_constants.dart';
import 'package:soundwave/movies/core/theme/cinestream_theme.dart';
import 'package:soundwave/movies/core/utils/cinestream_utils.dart';
import 'package:soundwave/movies/domain/entities/movie_entity.dart';
import 'package:soundwave/movies/presentation/providers/cinestream_providers.dart';
import 'package:soundwave/movies/widgets/movie_poster_image.dart';

/// Hero featured movie banner with auto-rotation, cinematic gradient overlay, and action buttons.
class MovieFeaturedBanner extends ConsumerStatefulWidget {
  const MovieFeaturedBanner({
    this.movie,
    this.movies = const [],
    this.onPlayTap,
    this.onDetailsTap,
    super.key,
  });

  final MovieEntity? movie;
  final List<MovieEntity> movies;
  final void Function(MovieEntity movie)? onPlayTap;
  final void Function(MovieEntity movie)? onDetailsTap;

  @override
  ConsumerState<MovieFeaturedBanner> createState() => _MovieFeaturedBannerState();
}

class _MovieFeaturedBannerState extends ConsumerState<MovieFeaturedBanner> {
  late final PageController _pageController;
  Timer? _rotationTimer;
  int _currentPage = 0;
  bool _isUserInteracting = false;

  List<MovieEntity> get _items {
    if (widget.movies.isNotEmpty) {
      return widget.movies.take(6).toList();
    }
    if (widget.movie != null) {
      return [widget.movie!];
    }
    return const [];
  }

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _startTimer();
  }

  void _startTimer() {
    _rotationTimer?.cancel();
    if (_items.length <= 1) return;
    _rotationTimer = Timer.periodic(const Duration(seconds: 7), (_) {
      if (!_isUserInteracting && mounted && _pageController.hasClients) {
        final nextPage = (_currentPage + 1) % _items.length;
        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOutCubic,
        );
      }
    });
  }

  @override
  void dispose() {
    _rotationTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    return Listener(
      onPointerDown: (_) => _isUserInteracting = true,
      onPointerUp: (_) => _isUserInteracting = false,
      onPointerCancel: (_) => _isUserInteracting = false,
      child: ClipRRect(
        borderRadius: CineStreamConstants.borderRadiusMd,
        child: SizedBox(
          height: 380,
          child: Stack(
            children: [
              PageView.builder(
                controller: _pageController,
                itemCount: items.length,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                itemBuilder: (context, index) {
                  return _buildBannerSlide(items[index]);
                },
              ),
              // Dots Indicator
              if (items.length > 1)
                Positioned(
                  top: 16,
                  right: 16,
                  child: Row(
                    children: List.generate(
                      items.length,
                      (dotIdx) => AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        height: 5,
                        width: _currentPage == dotIdx ? 16 : 6,
                        decoration: BoxDecoration(
                          color: _currentPage == dotIdx
                              ? CineStreamTheme.primary
                              : Colors.white38,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBannerSlide(MovieEntity movie) {
    final backdropUrl = CineStreamUtils.resolveBackdropUrl(movie.backdropPath) ??
        CineStreamUtils.resolvePosterUrl(movie.posterPath) ??
        CineStreamConstants.fallbackMovieImages.first;
    final year = CineStreamUtils.formatReleaseYear(movie.releaseDate);
    final rating = CineStreamUtils.formatRating(movie.rating);
    final isBookmarked =
        ref.watch(watchlistProvider).any((m) => m.id == movie.id);

    return Stack(
      fit: StackFit.expand,
      children: [
        MoviePosterImage(
          imageUrl: backdropUrl,
          borderRadius: BorderRadius.zero,
        ),
        // Dark gradient overlay
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                Colors.black.withValues(alpha: 0.1),
                Colors.black.withValues(alpha: 0.65),
                CineStreamTheme.background,
              ],
              stops: const [0.0, 0.3, 0.7, 1.0],
            ),
          ),
        ),
        // Content details
        Positioned(
          left: CineStreamConstants.spacing16,
          right: CineStreamConstants.spacing16,
          bottom: CineStreamConstants.spacing16,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: CineStreamTheme.primary,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      movie.isTv ? 'FEATURED SERIES' : 'FEATURED FILM',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.8,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: CineStreamConstants.spacing8),
                  Text(
                    '$year  •  ★ $rating',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: CineStreamTheme.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: CineStreamConstants.spacing6),
              Text(
                movie.title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: -0.3,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (movie.overview.isNotEmpty) ...[
                const SizedBox(height: CineStreamConstants.spacing4),
                Text(
                  movie.overview,
                  style: const TextStyle(
                    fontSize: 12,
                    color: CineStreamTheme.textSecondary,
                    height: 1.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: CineStreamConstants.spacing12),
              // Action Buttons: Play, Watchlist, More Info
              Row(
                children: [
                  FilledButton.icon(
                    onPressed: () => widget.onPlayTap?.call(movie),
                    icon: const Icon(FluentIcons.play_24_filled, size: 16),
                    label: const Text('Play'),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                        horizontal: CineStreamConstants.spacing16,
                        vertical: CineStreamConstants.spacing10,
                      ),
                    ),
                  ),
                  const SizedBox(width: CineStreamConstants.spacing8),
                  IconButton.filledTonal(
                    tooltip: isBookmarked ? 'Remove from My List' : 'Add to My List',
                    onPressed: () {
                      ref.read(watchlistProvider.notifier).toggleWatchlist(movie);
                    },
                    icon: Icon(
                      isBookmarked
                          ? FluentIcons.bookmark_24_filled
                          : FluentIcons.add_24_regular,
                      color: isBookmarked ? CineStreamTheme.primary : Colors.white,
                      size: 18,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white24,
                    ),
                  ),
                  const SizedBox(width: CineStreamConstants.spacing8),
                  OutlinedButton.icon(
                    onPressed: () => widget.onDetailsTap?.call(movie),
                    icon: const Icon(FluentIcons.info_24_regular, size: 16),
                    label: const Text('More Info'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white54),
                      padding: const EdgeInsets.symmetric(
                        horizontal: CineStreamConstants.spacing12,
                        vertical: CineStreamConstants.spacing10,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
