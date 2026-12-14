import 'dart:async';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soundwave/movies/core/constants/cinestream_constants.dart';
import 'package:soundwave/movies/core/theme/cinestream_theme.dart';
import 'package:soundwave/movies/presentation/providers/cinestream_providers.dart';
import 'package:soundwave/movies/presentation/screens/cinestream_details_page.dart';
import 'package:soundwave/movies/presentation/widgets/movie_card.dart';
import 'package:soundwave/movies/widgets/movie_error_widget.dart';

/// Complete CineStream Search Screen with 400ms debounce, search history,
/// multi-filter (Type, Genre, Rating), and Kids Mode protection.
class CineStreamSearchScreen extends ConsumerStatefulWidget {
  const CineStreamSearchScreen({super.key});

  @override
  ConsumerState<CineStreamSearchScreen> createState() => _CineStreamSearchScreenState();
}

class _CineStreamSearchScreenState extends ConsumerState<CineStreamSearchScreen> {
  final TextEditingController _textController = TextEditingController();
  Timer? _debounceTimer;

  static const List<({int id, String name})> _popularGenres = [
    (id: 28, name: 'Action'),
    (id: 35, name: 'Comedy'),
    (id: 18, name: 'Drama'),
    (id: 53, name: 'Thriller'),
    (id: 878, name: 'Sci-Fi'),
    (id: 16, name: 'Animation'),
  ];

  static const List<({int id, String name})> _kidsGenres = [
    (id: 16, name: 'Animation'),
    (id: 10751, name: 'Family'),
    (id: 35, name: 'Comedy'),
    (id: 12, name: 'Adventure'),
    (id: 14, name: 'Fantasy'),
  ];

  @override
  void initState() {
    super.initState();
    _textController.text = ref.read(movieSearchQueryProvider);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _textController.dispose();
    super.dispose();
  }

  void _onQueryChanged(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      ref.read(movieSearchQueryProvider.notifier).setQuery(query);
      if (query.trim().isNotEmpty) {
        ref.read(searchHistoryProvider.notifier).addQuery(query);
      }
    });
  }

  void _runSearch(String query) {
    _textController.text = query;
    ref.read(movieSearchQueryProvider.notifier).setQuery(query);
    ref.read(searchHistoryProvider.notifier).addQuery(query);
  }

  void _clearSearch() {
    _textController.clear();
    _debounceTimer?.cancel();
    ref.read(movieSearchQueryProvider.notifier).clear();
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(movieSearchQueryProvider);
    final history = ref.watch(searchHistoryProvider);
    final filter = ref.watch(searchFilterProvider);
    final isKids = ref.watch(isKidsModeProvider);
    final resultsAsync = ref.watch(searchResultsProvider);

    return Scaffold(
      backgroundColor: CineStreamTheme.background,
      appBar: AppBar(
        backgroundColor: CineStreamTheme.surface,
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: TextField(
            controller: _textController,
            onChanged: _onQueryChanged,
            onSubmitted: _runSearch,
            style: const TextStyle(color: Colors.white, fontSize: 15),
            decoration: InputDecoration(
              hintText: isKids
                  ? 'Search animated & kids movies...'
                  : 'Search movies, TV shows, actors...',
              hintStyle: const TextStyle(color: CineStreamTheme.textMuted),
              prefixIcon: const Icon(
                FluentIcons.search_24_regular,
                color: CineStreamTheme.textSecondary,
              ),
              suffixIcon: query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(FluentIcons.dismiss_24_regular, size: 18),
                      onPressed: _clearSearch,
                    )
                  : null,
              filled: true,
              fillColor: CineStreamTheme.card,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // Filter Chips Row
          _buildFilterBar(filter, isKids),

          // Content: Search History OR Results Grid
          Expanded(
            child: query.isEmpty && history.isNotEmpty
                ? _buildSearchHistory(history)
                : _buildResultsView(resultsAsync),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar(SearchFilterState filter, bool isKids) {
    final genreList = isKids ? _kidsGenres : _popularGenres;
    return Container(
      color: CineStreamTheme.surface,
      padding: const EdgeInsets.symmetric(
        horizontal: CineStreamConstants.spacing16,
        vertical: CineStreamConstants.spacing8,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            // All / Movies / TV Segment
            _buildTypeFilterChip(
              label: 'All',
              selected: filter.type == SearchMediaTypeFilter.all,
              onTap: () => ref
                  .read(searchFilterProvider.notifier)
                  .setType(SearchMediaTypeFilter.all),
            ),
            const SizedBox(width: 8),
            _buildTypeFilterChip(
              label: 'Movies',
              selected: filter.type == SearchMediaTypeFilter.movie,
              onTap: () => ref
                  .read(searchFilterProvider.notifier)
                  .setType(SearchMediaTypeFilter.movie),
            ),
            const SizedBox(width: 8),
            _buildTypeFilterChip(
              label: 'TV Shows',
              selected: filter.type == SearchMediaTypeFilter.tv,
              onTap: () => ref
                  .read(searchFilterProvider.notifier)
                  .setType(SearchMediaTypeFilter.tv),
            ),
            const SizedBox(width: 12),
            Container(width: 1, height: 20, color: Colors.white24),
            const SizedBox(width: 12),

            // Genre quick filters
            ...genreList.map((g) {
              final isSelected = filter.genreId == g.id;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(g.name),
                  selected: isSelected,
                  selectedColor: CineStreamTheme.primary,
                  backgroundColor: CineStreamTheme.card,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : CineStreamTheme.textSecondary,
                  ),
                  onSelected: (selected) {
                    if (selected) {
                      ref.read(searchFilterProvider.notifier).setGenre(g.id);
                    } else {
                      ref.read(searchFilterProvider.notifier).clearGenre();
                    }
                  },
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeFilterChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? CineStreamTheme.primary : CineStreamTheme.card,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: selected ? Colors.white : CineStreamTheme.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildSearchHistory(List<String> history) {
    return ListView(
      padding: const EdgeInsets.all(CineStreamConstants.spacing16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent Searches',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            TextButton(
              onPressed: () {
                ref.read(searchHistoryProvider.notifier).clearAll();
              },
              child: const Text(
                'Clear All',
                style: TextStyle(color: CineStreamTheme.primary, fontSize: 12),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: history.map((q) {
            return InputChip(
              label: Text(q),
              backgroundColor: CineStreamTheme.card,
              labelStyle: const TextStyle(
                color: CineStreamTheme.textPrimary,
                fontSize: 13,
              ),
              onPressed: () => _runSearch(q),
              onDeleted: () {
                ref.read(searchHistoryProvider.notifier).removeQuery(q);
              },
              deleteIconColor: CineStreamTheme.textMuted,
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildResultsView(AsyncValue resultsAsync) {
    return resultsAsync.when(
      data: (paginated) {
        final movies = paginated.movies;
        if (movies.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    FluentIcons.search_24_regular,
                    size: 48,
                    color: CineStreamTheme.textMuted,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No results found',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Try different keywords, adjust genre filters, or check spelling.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: CineStreamTheme.textSecondary,
                      fontSize: 13,
                    ),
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
          itemCount: movies.length,
          itemBuilder: (context, index) {
            final movie = movies[index];
            return MovieCard(
              movie: movie,
              onTap: () {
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
            );
          },
        );
      },
      loading: () => const Center(
        child: CircularProgressIndicator(color: CineStreamTheme.primary),
      ),
      error: (error, _) => Center(
        child: MovieErrorWidget(
          error: error,
          onRetry: () => ref.invalidate(searchResultsProvider),
        ),
      ),
    );
  }
}
