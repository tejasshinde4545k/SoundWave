import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soundwave/movies/core/constants/cinestream_constants.dart';
import 'package:soundwave/movies/core/theme/cinestream_theme.dart';
import 'package:soundwave/movies/domain/entities/movie_entity.dart';
import 'package:soundwave/movies/presentation/providers/cinestream_providers.dart';
import 'package:soundwave/movies/presentation/screens/cinestream_details_page.dart';
import 'package:soundwave/movies/presentation/widgets/movie_card.dart';
import 'package:soundwave/movies/widgets/movie_error_widget.dart';

/// Paginated Genre Discovery Screen with infinite scrolling.
class CineStreamGenreDiscoveryScreen extends ConsumerStatefulWidget {
  const CineStreamGenreDiscoveryScreen({
    required this.genreId,
    required this.genreName,
    this.isTv = false,
    super.key,
  });

  final int genreId;
  final String genreName;
  final bool isTv;

  @override
  ConsumerState<CineStreamGenreDiscoveryScreen> createState() =>
      _CineStreamGenreDiscoveryScreenState();
}

class _CineStreamGenreDiscoveryScreenState
    extends ConsumerState<CineStreamGenreDiscoveryScreen> {
  final ScrollController _scrollController = ScrollController();
  final List<MovieEntity> _items = [];
  int _currentPage = 1;
  int _totalPages = 1;
  bool _isLoadingMore = false;
  bool _hasInitialLoaded = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _fetchPage(1);
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 300 &&
        !_isLoadingMore &&
        _currentPage < _totalPages) {
      _fetchPage(_currentPage + 1);
    }
  }

  Future<void> _fetchPage(int page) async {
    if (_isLoadingMore) return;
    setState(() {
      _isLoadingMore = true;
      _error = null;
    });

    try {
      final repo = ref.read(movieRepositoryProvider);
      final isKids = ref.read(isKidsModeProvider);
      final paginated = widget.isTv
          ? await repo.discoverTvByGenre(widget.genreId, page: page)
          : await repo.discoverMoviesByGenre(widget.genreId, page: page);

      var safe = paginated.movies;
      if (isKids) {
        safe = safe.where((m) => !m.adult).toList();
      }

      setState(() {
        _currentPage = page;
        _totalPages = paginated.totalPages;
        if (page == 1) {
          _items.clear();
        }
        _items.addAll(safe);
        _hasInitialLoaded = true;
        _isLoadingMore = false;
      });
    } catch (e) {
      setState(() {
        _error = e;
        _isLoadingMore = false;
        _hasInitialLoaded = true;
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: CineStreamTheme.darkTheme,
      child: Scaffold(
        backgroundColor: CineStreamTheme.background,
        appBar: AppBar(
          backgroundColor: CineStreamTheme.surface,
          leading: IconButton(
            icon: const Icon(FluentIcons.chevron_left_24_regular),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            '${widget.genreName} ${widget.isTv ? 'Series' : 'Movies'}',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        body: !_hasInitialLoaded
            ? const Center(
                child: CircularProgressIndicator(color: CineStreamTheme.primary),
              )
            : _error != null && _items.isEmpty
                ? Center(
                    child: MovieErrorWidget(
                      error: _error!,
                      onRetry: () => _fetchPage(1),
                    ),
                  )
                : RefreshIndicator(
                    color: CineStreamTheme.primary,
                    backgroundColor: CineStreamTheme.card,
                    onRefresh: () => _fetchPage(1),
                    child: GridView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(CineStreamConstants.spacing16),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        childAspectRatio: 0.58,
                        crossAxisSpacing: CineStreamConstants.spacing12,
                        mainAxisSpacing: CineStreamConstants.spacing16,
                      ),
                      itemCount: _items.length + (_isLoadingMore ? 3 : 0),
                      itemBuilder: (context, index) {
                        if (index >= _items.length) {
                          return Container(
                            decoration: BoxDecoration(
                              color: CineStreamTheme.card,
                              borderRadius: CineStreamConstants.borderRadiusSm,
                            ),
                          );
                        }
                        final movie = _items[index];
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
                    ),
                  ),
      ),
    );
  }
}

