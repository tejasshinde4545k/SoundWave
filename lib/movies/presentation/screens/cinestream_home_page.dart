import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:soundwave/movies/core/constants/cinestream_constants.dart';
import 'package:soundwave/movies/core/network/connectivity_service.dart';
import 'package:soundwave/movies/core/theme/cinestream_theme.dart';
import 'package:soundwave/movies/core/utils/cinestream_utils.dart';
import 'package:soundwave/movies/domain/entities/movie_entity.dart';
import 'package:soundwave/movies/presentation/providers/cinestream_providers.dart';
import 'package:soundwave/movies/presentation/screens/cinestream_details_page.dart';
import 'package:soundwave/movies/presentation/screens/cinestream_downloads_page.dart';
import 'package:soundwave/movies/presentation/screens/cinestream_explore_screen.dart';
import 'package:soundwave/movies/presentation/screens/cinestream_player_page.dart';
import 'package:soundwave/movies/presentation/screens/cinestream_search_screen.dart';
import 'package:soundwave/movies/presentation/widgets/movie_card.dart';
import 'package:soundwave/movies/presentation/widgets/movie_featured_banner.dart';
import 'package:soundwave/movies/presentation/widgets/movie_shelf.dart';
import 'package:soundwave/movies/routing/cinestream_routes.dart';
import 'package:soundwave/movies/widgets/close_button.dart';
import 'package:soundwave/movies/widgets/movie_poster_image.dart';

/// Complete CineStream Home Screen with auto-rotating Hero Banner,
/// 15 Horizontally Scrolling Shelves, Recommendations, and Offline Mode indicator.
class CineStreamHomePage extends ConsumerStatefulWidget {
  const CineStreamHomePage({super.key});

  @override
  ConsumerState<CineStreamHomePage> createState() => _CineStreamHomePageState();
}

class _CineStreamHomePageState extends ConsumerState<CineStreamHomePage> {
  int _selectedIndex = 0;

  void _navigateToDetails(BuildContext context, MovieEntity movie) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CineStreamDetailsPage(
          movieId: movie.id,
          mediaType: movie.mediaType,
          movie: movie,
        ),
      ),
    );
  }

  void _navigateToPlayer(BuildContext context, MovieEntity movie) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CineStreamPlayerPage(
          tmdbId: movie.id,
          title: movie.title,
          isTv: movie.isTv,
          movie: movie,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeProfile = ref.watch(activeProfileProvider);
    final isKidsMode = ref.watch(isKidsModeProvider);
    final watchlist = ref.watch(watchlistProvider);
    final isOnline = ref.watch(isOnlineProvider).value ?? true;

    return Theme(
      data: CineStreamTheme.darkTheme,
      child: Scaffold(
        backgroundColor: CineStreamTheme.background,
        appBar: AppBar(
          backgroundColor: CineStreamTheme.background,
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                FluentIcons.play_24_filled,
                color: CineStreamTheme.primary,
                size: 26,
              ),
              const SizedBox(width: 8),
              const Text(
                'CineStream',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              if (isKidsMode) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.amber,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'KIDS',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ],
          ),
          actions: [
            // Settings button
            IconButton(
              tooltip: 'Settings',
              icon: const Icon(FluentIcons.settings_24_regular),
              onPressed: () => context.go(CineStreamRoutes.settings),
            ),
            // Active Profile quick-switch button
            InkWell(
              onTap: () => context.go(CineStreamRoutes.profiles),
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 13,
                      backgroundColor:
                          isKidsMode ? Colors.amber : CineStreamTheme.primary,
                      child: Text(
                        activeProfile.name.isNotEmpty
                            ? activeProfile.name[0].toUpperCase()
                            : 'U',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: isKidsMode ? Colors.black : Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      activeProfile.name,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            IconButton(
              tooltip: 'Close app',
              icon: const Icon(FluentIcons.dismiss_24_regular),
              onPressed: () => confirmMovieCloseApp(context),
            ),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          backgroundColor: CineStreamTheme.surface,
          destinations: [
            const NavigationDestination(
              icon: Icon(FluentIcons.home_24_regular),
              selectedIcon:
                  Icon(FluentIcons.home_24_filled, color: CineStreamTheme.primary),
              label: 'Home',
            ),
            const NavigationDestination(
              icon: Icon(FluentIcons.compass_northwest_24_regular),
              selectedIcon: Icon(
                FluentIcons.compass_northwest_24_filled,
                color: CineStreamTheme.primary,
              ),
              label: 'Explore',
            ),
            const NavigationDestination(
              icon: Icon(FluentIcons.search_24_regular),
              selectedIcon:
                  Icon(FluentIcons.search_24_filled, color: CineStreamTheme.primary),
              label: 'Search',
            ),
            NavigationDestination(
              icon: const Icon(FluentIcons.heart_24_regular),
              selectedIcon:
                  const Icon(FluentIcons.heart_24_filled, color: CineStreamTheme.primary),
              label: 'My List (${watchlist.length})',
            ),
            const NavigationDestination(
              icon: Icon(FluentIcons.arrow_download_24_regular),
              selectedIcon: Icon(
                FluentIcons.arrow_download_24_filled,
                color: CineStreamTheme.primary,
              ),
              label: 'Downloads',
            ),
          ],
          onDestinationSelected: (index) {
            setState(() => _selectedIndex = index);
          },
        ),
        body: Column(
          children: [
            // Offline Notification Banner
            if (!isOnline)
              Container(
                width: double.infinity,
                color: const Color(0xFFE65100),
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(FluentIcons.wifi_off_24_regular, size: 14, color: Colors.white),
                    SizedBox(width: 6),
                    Text(
                      'Offline Mode • Showing cached content',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),

            Expanded(
              child: IndexedStack(
                index: _selectedIndex,
                children: [
                  _buildHomeContent(context),
                  const CineStreamExploreScreen(),
                  const CineStreamSearchScreen(),
                  _buildMyListView(context, watchlist, activeProfile.name),
                  const CineStreamDownloadsPage(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeContent(BuildContext context) {
    final trendingMovies = ref.watch(trendingMoviesProvider);
    final popularMovies = ref.watch(popularMoviesProvider);
    final popularTv = ref.watch(popularTvProvider);
    final topRatedMovies = ref.watch(topRatedMoviesProvider);
    final topRatedTv = ref.watch(topRatedTvProvider);
    final nowPlaying = ref.watch(nowPlayingMoviesProvider);
    final upcoming = ref.watch(upcomingMoviesProvider);
    final actionMovies = ref.watch(actionMoviesProvider);
    final comedyMovies = ref.watch(comedyMoviesProvider);
    final dramaMovies = ref.watch(dramaMoviesProvider);
    final thrillerMovies = ref.watch(thrillerMoviesProvider);
    final sciFiMovies = ref.watch(sciFiMoviesProvider);
    final continueWatching = ref.watch(continueWatchingProvider);
    final watchlist = ref.watch(watchlistProvider);

    // Personalized Recommendations
    final personalizedRecs = ref.watch(personalizedRecommendationsProvider);
    final becauseWatched = ref.watch(becauseYouWatchedProvider);
    final discoverNew = ref.watch(discoverSomethingNewProvider);

    return RefreshIndicator(
      color: CineStreamTheme.primary,
      backgroundColor: CineStreamTheme.card,
      onRefresh: () async {
        ref
          ..invalidate(trendingMoviesProvider)
          ..invalidate(popularMoviesProvider)
          ..invalidate(popularTvProvider)
          ..invalidate(topRatedMoviesProvider)
          ..invalidate(personalizedRecommendationsProvider);
      },
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Featured Hero Banner with Auto-Rotation
          trendingMovies.when(
            data: (paginated) => Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: CineStreamConstants.spacing16,
                vertical: CineStreamConstants.spacing8,
              ),
              child: MovieFeaturedBanner(
                movies: paginated.movies,
                onPlayTap: (movie) => _navigateToPlayer(context, movie),
                onDetailsTap: (movie) => _navigateToDetails(context, movie),
              ),
            ),
            loading: () => Container(
              height: 380,
              margin: const EdgeInsets.all(CineStreamConstants.spacing16),
              decoration: BoxDecoration(
                color: CineStreamTheme.card,
                borderRadius: CineStreamConstants.borderRadiusMd,
              ),
            ),
            error: (_, __) => const SizedBox.shrink(),
          ),

          const SizedBox(height: CineStreamConstants.spacing16),

          // Continue Watching Shelf
          if (continueWatching.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: CineStreamConstants.spacing16,
                vertical: CineStreamConstants.spacing8,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Continue Watching',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    '${continueWatching.length} item(s)',
                    style: const TextStyle(
                      fontSize: 12,
                      color: CineStreamTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 165,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: CineStreamConstants.spacing16,
                ),
                scrollDirection: Axis.horizontal,
                itemCount: continueWatching.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(width: CineStreamConstants.spacing12),
                itemBuilder: (context, index) {
                  final item = continueWatching[index];
                  final backdrop =
                      CineStreamUtils.resolveBackdropUrl(item.movie.backdropPath) ??
                          CineStreamUtils.resolvePosterUrl(item.movie.posterPath);

                  return InkWell(
                    onTap: () => _navigateToPlayer(context, item.movie),
                    borderRadius: CineStreamConstants.borderRadiusSm,
                    child: Container(
                      width: 220,
                      decoration: BoxDecoration(
                        color: CineStreamTheme.card,
                        borderRadius: CineStreamConstants.borderRadiusSm,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                MoviePosterImage(
                                  imageUrl: backdrop,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(8),
                                  ),
                                ),
                                const Center(
                                  child: CircleAvatar(
                                    radius: 18,
                                    backgroundColor: Colors.black54,
                                    child: Icon(
                                      FluentIcons.play_24_filled,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          LinearProgressIndicator(
                            value: item.progress,
                            color: CineStreamTheme.primary,
                            backgroundColor: CineStreamTheme.border,
                            minHeight: 3,
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: Text(
                              item.movie.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: CineStreamConstants.spacing16),
          ],

          // Because You Watched shelf
          becauseWatched.when(
            data: (data) {
              if (data == null || data.recommendations.isEmpty) {
                return const SizedBox.shrink();
              }
              return MovieShelf(
                title: 'Because You Watched ${data.sourceTitle}',
                movies: data.recommendations,
                onMovieTap: (m) => _navigateToDetails(context, m),
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),

          // Recommended For You (Personalized local engine)
          personalizedRecs.when(
            data: (recs) {
              if (recs.isEmpty) return const SizedBox.shrink();
              return MovieShelf(
                title: 'Recommended For You',
                movies: recs,
                onMovieTap: (m) => _navigateToDetails(context, m),
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),

          // Discover Something New
          discoverNew.when(
            data: (movies) {
              if (movies.isEmpty) return const SizedBox.shrink();
              return MovieShelf(
                title: 'Discover Something New',
                movies: movies,
                onMovieTap: (m) => _navigateToDetails(context, m),
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),

          // My List Shelf
          if (watchlist.isNotEmpty) ...[
            MovieShelf(
              title: 'My List',
              movies: watchlist,
              onMovieTap: (m) => _navigateToDetails(context, m),
            ),
          ],

          // 1. Trending Now
          MovieShelf(
            title: 'Trending Now',
            moviesAsync: trendingMovies,
            onMovieTap: (m) => _navigateToDetails(context, m),
          ),

          // 2. Popular Movies
          MovieShelf(
            title: 'Popular Movies',
            moviesAsync: popularMovies,
            onMovieTap: (m) => _navigateToDetails(context, m),
          ),

          // 3. Popular TV Shows
          MovieShelf(
            title: 'Popular TV Shows',
            moviesAsync: popularTv,
            onMovieTap: (m) => _navigateToDetails(context, m),
          ),

          // 4. Top Rated Movies
          MovieShelf(
            title: 'Top Rated Movies',
            moviesAsync: topRatedMovies,
            onMovieTap: (m) => _navigateToDetails(context, m),
          ),

          // 5. Top Rated TV Shows
          MovieShelf(
            title: 'Top Rated TV Shows',
            moviesAsync: topRatedTv,
            onMovieTap: (m) => _navigateToDetails(context, m),
          ),

          // 6. Now Playing
          MovieShelf(
            title: 'Now Playing in Theaters',
            moviesAsync: nowPlaying,
            onMovieTap: (m) => _navigateToDetails(context, m),
          ),

          // 7. Upcoming Movies
          MovieShelf(
            title: 'Upcoming Movies',
            moviesAsync: upcoming,
            onMovieTap: (m) => _navigateToDetails(context, m),
          ),

          // 8. Action & Adventure
          MovieShelf(
            title: 'Action & Adventure',
            moviesAsync: actionMovies,
            onMovieTap: (m) => _navigateToDetails(context, m),
          ),

          // 9. Comedy
          MovieShelf(
            title: 'Comedy',
            moviesAsync: comedyMovies,
            onMovieTap: (m) => _navigateToDetails(context, m),
          ),

          // 10. Drama
          MovieShelf(
            title: 'Drama',
            moviesAsync: dramaMovies,
            onMovieTap: (m) => _navigateToDetails(context, m),
          ),

          // 11. Thriller
          MovieShelf(
            title: 'Thrillers',
            moviesAsync: thrillerMovies,
            onMovieTap: (m) => _navigateToDetails(context, m),
          ),

          // 12. Sci-Fi & Fantasy
          MovieShelf(
            title: 'Sci-Fi & Fantasy',
            moviesAsync: sciFiMovies,
            onMovieTap: (m) => _navigateToDetails(context, m),
          ),

          const SizedBox(height: CineStreamConstants.spacing32),
        ],
      ),
    );
  }

  Widget _buildMyListView(
    BuildContext context,
    List<MovieEntity> watchlist,
    String profileName,
  ) {
    if (watchlist.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                FluentIcons.heart_24_regular,
                size: 48,
                color: CineStreamTheme.textMuted,
              ),
              const SizedBox(height: 16),
              const Text(
                'Your Watchlist is empty',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Tap the bookmark icon on any movie or TV show to add it to "$profileName" watchlist.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: CineStreamTheme.textSecondary),
              ),
            ],
          ),
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(CineStreamConstants.spacing16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.58,
        crossAxisSpacing: CineStreamConstants.spacing12,
        mainAxisSpacing: CineStreamConstants.spacing16,
      ),
      itemCount: watchlist.length,
      itemBuilder: (context, index) {
        final movie = watchlist[index];
        return MovieCard(
          movie: movie,
          onTap: () => _navigateToDetails(context, movie),
        );
      },
    );
  }
}
