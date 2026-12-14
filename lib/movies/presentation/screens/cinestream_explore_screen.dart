import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soundwave/movies/core/constants/cinestream_constants.dart';
import 'package:soundwave/movies/core/theme/cinestream_theme.dart';
import 'package:soundwave/movies/presentation/providers/cinestream_providers.dart';
import 'package:soundwave/movies/presentation/screens/cinestream_details_page.dart';
import 'package:soundwave/movies/presentation/screens/cinestream_genre_discovery_screen.dart';
import 'package:soundwave/movies/presentation/widgets/movie_shelf.dart';

/// Categories metadata for Explore Grid.
class _GenreCardData {
  const _GenreCardData({
    required this.id,
    required this.name,
    required this.icon,
    required this.colors,
  });

  final int id;
  final String name;
  final IconData icon;
  final List<Color> colors;
}

/// CineStream Explore Screen with Genre Category Grid and Quick Shelves.
class CineStreamExploreScreen extends ConsumerWidget {
  const CineStreamExploreScreen({super.key});

  static const List<_GenreCardData> _categories = [
    _GenreCardData(
      id: 28,
      name: 'Action',
      icon: FluentIcons.flash_24_filled,
      colors: [Color(0xFFE50914), Color(0xFFB81D24)],
    ),
    _GenreCardData(
      id: 35,
      name: 'Comedy',
      icon: FluentIcons.emoji_smile_slight_24_filled,
      colors: [Color(0xFFFF9800), Color(0xFFF57C00)],
    ),
    _GenreCardData(
      id: 18,
      name: 'Drama',
      icon: FluentIcons.heart_24_filled,
      colors: [Color(0xFF9C27B0), Color(0xFF6A1B9A)],
    ),
    _GenreCardData(
      id: 27,
      name: 'Horror',
      icon: FluentIcons.weather_moon_24_filled,
      colors: [Color(0xFF212121), Color(0xFF424242)],
    ),
    _GenreCardData(
      id: 878,
      name: 'Sci-Fi',
      icon: FluentIcons.rocket_24_filled,
      colors: [Color(0xFF00BCD4), Color(0xFF0097A7)],
    ),
    _GenreCardData(
      id: 10749,
      name: 'Romance',
      icon: FluentIcons.heart_circle_24_filled,
      colors: [Color(0xFFE91E63), Color(0xFFC2185B)],
    ),
    _GenreCardData(
      id: 99,
      name: 'Documentary',
      icon: FluentIcons.video_clip_24_filled,
      colors: [Color(0xFF4CAF50), Color(0xFF388E3C)],
    ),
    _GenreCardData(
      id: 10751,
      name: 'Family',
      icon: FluentIcons.people_24_filled,
      colors: [Color(0xFF3F51B5), Color(0xFF303F9F)],
    ),
    _GenreCardData(
      id: 16,
      name: 'Animation',
      icon: FluentIcons.sparkle_24_filled,
      colors: [Color(0xFFFF5722), Color(0xFFE64A19)],
    ),
    _GenreCardData(
      id: 53,
      name: 'Thriller',
      icon: FluentIcons.eye_24_filled,
      colors: [Color(0xFF607D8B), Color(0xFF455A64)],
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final topRated = ref.watch(topRatedMoviesProvider);
    final popularTv = ref.watch(popularTvProvider);

    return Scaffold(
      backgroundColor: CineStreamTheme.background,
      appBar: AppBar(
        backgroundColor: CineStreamTheme.surface,
        title: const Text(
          'Explore Genres & Shows',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: CineStreamConstants.spacing16),
        children: [
          // Genre Grid Header
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: CineStreamConstants.spacing16),
            child: Text(
              'Browse by Genre',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: CineStreamConstants.spacing12),

          // Categories Grid
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: CineStreamConstants.spacing16),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 2.2,
                crossAxisSpacing: CineStreamConstants.spacing12,
                mainAxisSpacing: CineStreamConstants.spacing12,
              ),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final cat = _categories[index];
                return InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => CineStreamGenreDiscoveryScreen(
                          genreId: cat.id,
                          genreName: cat.name,
                        ),
                      ),
                    );
                  },
                  borderRadius: CineStreamConstants.borderRadiusSm,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: cat.colors,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: CineStreamConstants.borderRadiusSm,
                    ),
                    padding: const EdgeInsets.all(CineStreamConstants.spacing12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          cat.name,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Icon(cat.icon, color: Colors.white70, size: 24),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: CineStreamConstants.spacing24),

          // Quick Shelf: Top Rated Movies
          MovieShelf(
            title: 'Top Rated Movies',
            moviesAsync: topRated,
            onMovieTap: (movie) {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => CineStreamDetailsPage(
                    movieId: movie.id,
                    mediaType: movie.mediaType,
                    movie: movie,
                  ),
                ),
              );
            },
          ),

          // Quick Shelf: Popular TV Shows
          MovieShelf(
            title: 'Trending Series',
            moviesAsync: popularTv,
            onMovieTap: (show) {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => CineStreamDetailsPage(
                    movieId: show.id,
                    mediaType: 'tv',
                    movie: show,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

