import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:soundwave/movies/core/constants/cinestream_constants.dart';
import 'package:soundwave/movies/core/theme/cinestream_theme.dart';
import 'package:soundwave/movies/core/utils/cinestream_utils.dart';
import 'package:soundwave/movies/domain/entities/media_details_entity.dart';
import 'package:soundwave/movies/domain/entities/movie_entity.dart';
import 'package:soundwave/movies/domain/entities/tv_episode_entity.dart';
import 'package:soundwave/movies/presentation/providers/cinestream_providers.dart';
import 'package:soundwave/movies/presentation/screens/cinestream_player_page.dart';
import 'package:soundwave/movies/presentation/widgets/movie_card.dart';
import 'package:soundwave/movies/routing/cinestream_routes.dart';
import 'package:soundwave/movies/widgets/movie_error_widget.dart';
import 'package:soundwave/movies/widgets/movie_poster_image.dart';

/// Full-featured Movie and TV Show Details Page with Cast, Trailers,
/// Season/Episode Browser, Similar Content, and Local Watchlist.
class CineStreamDetailsPage extends ConsumerStatefulWidget {
  const CineStreamDetailsPage({
    this.movieId,
    this.mediaType = 'movie',
    this.movie,
    this.title = 'Interstellar',
    this.overview =
        'A team of explorers travel through a wormhole in space in an attempt to ensure humanity’s survival.',
    this.releaseYear = '2014',
    this.rating = '8.6',
    this.duration = '2h 49m',
    this.backdropUrl =
        'https://image.tmdb.org/t/p/w780/1pdfLvkbY9ohJlCjQH2CZjjYVvJ.jpg',
    super.key,
  });

  final int? movieId;
  final String mediaType;
  final MovieEntity? movie;
  final String title;
  final String overview;
  final String releaseYear;
  final String rating;
  final String duration;
  final String backdropUrl;

  @override
  ConsumerState<CineStreamDetailsPage> createState() => _CineStreamDetailsPageState();
}

class _CineStreamDetailsPageState extends ConsumerState<CineStreamDetailsPage> {
  int _selectedSeasonNumber = 1;

  int get _resolvedId => widget.movieId ?? widget.movie?.id ?? 157336;
  String get _resolvedMediaType =>
      widget.movie?.mediaType ?? widget.mediaType;

  @override
  Widget build(BuildContext context) {
    final isKids = ref.watch(isKidsModeProvider);
    final detailsAsync = ref.watch(
      mediaDetailsFamilyProvider(
        (id: _resolvedId, mediaType: _resolvedMediaType),
      ),
    );

    return Theme(
      data: CineStreamTheme.darkTheme,
      child: Scaffold(
        backgroundColor: CineStreamTheme.background,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(FluentIcons.chevron_left_24_regular),
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(CineStreamRoutes.home);
              }
            },
          ),
          actions: [
            IconButton(
              tooltip: 'Share',
              icon: const Icon(FluentIcons.share_24_regular),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Sharing "${widget.title}"'),
                    duration: const Duration(seconds: 2),
                    backgroundColor: CineStreamTheme.card,
                  ),
                );
              },
            ),
          ],
        ),
        body: detailsAsync.when(
          data: (details) => _buildContent(context, details, isKids),
          loading: () => _buildFallbackOrLoading(isLoading: true),
          error: (error, _) => _buildFallbackOrError(error),
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    MediaDetailsEntity details,
    bool isKids,
  ) {
    if (isKids &&
        !CineStreamUtils.isSuitableForKids(
          adult: details.adult,
          genreIds: details.genres.map((g) => g.id).toList(),
          certification: details.certification,
        )) {
      return _buildKidsRestrictedNotice(context);
    }

    final movieEntity = details.toMovieEntity();
    final isBookmarked =
        ref.watch(watchlistProvider).any((m) => m.id == details.id);
    final backdrop =
        CineStreamUtils.resolveBackdropUrl(details.backdropPath) ??
            CineStreamUtils.resolvePosterUrl(details.posterPath) ??
            widget.backdropUrl;
    final year = CineStreamUtils.formatReleaseYear(details.releaseDate);
    final rating = CineStreamUtils.formatRating(details.rating);
    final runtimeStr = details.isTv
        ? '${details.numberOfSeasons ?? details.seasons.length} Season(s)'
        : CineStreamUtils.formatRuntime(details.runtimeMinutes);

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        // Backdrop Hero Header
        Stack(
          alignment: Alignment.bottomLeft,
          children: [
            SizedBox(
              height: 340,
              width: double.infinity,
              child: MoviePosterImage(
                imageUrl: backdrop,
                borderRadius: BorderRadius.zero,
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.2),
                      Colors.black.withValues(alpha: 0.75),
                      CineStreamTheme.background,
                    ],
                    stops: const [0.0, 0.4, 0.8, 1.0],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(CineStreamConstants.spacing16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    details.title,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: -0.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: CineStreamConstants.spacing8),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    children: [
                      Text(
                        year,
                        style: const TextStyle(
                          color: CineStreamTheme.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Text(
                        '•',
                        style: TextStyle(color: CineStreamTheme.textMuted),
                      ),
                      if (details.certification != null &&
                          details.certification!.isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: CineStreamTheme.textMuted),
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: Text(
                            details.certification!,
                            style: const TextStyle(
                              fontSize: 10,
                              color: CineStreamTheme.textSecondary,
                            ),
                          ),
                        ),
                        const Text(
                          '•',
                          style: TextStyle(color: CineStreamTheme.textMuted),
                        ),
                      ],
                      Text(
                        runtimeStr,
                        style: const TextStyle(
                          color: CineStreamTheme.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Text(
                        '•',
                        style: TextStyle(color: CineStreamTheme.textMuted),
                      ),
                      Text(
                        '★ $rating',
                        style: const TextStyle(
                          color: Colors.amber,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),

        // Action Buttons Row (Play, My List, Trailer)
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: CineStreamConstants.spacing16,
            vertical: CineStreamConstants.spacing12,
          ),
          child: Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => CineStreamPlayerPage(
                          tmdbId: details.id,
                          title: details.title,
                          isTv: details.isTv,
                          movie: movieEntity,
                          season: details.isTv ? _selectedSeasonNumber : 1,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(FluentIcons.play_24_filled, size: 18),
                  label: Text(details.isTv ? 'Watch S1:E1' : 'Play'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(width: CineStreamConstants.spacing12),
              OutlinedButton.icon(
                onPressed: () {
                  ref.read(watchlistProvider.notifier).toggleWatchlist(movieEntity);
                },
                icon: Icon(
                  isBookmarked
                      ? FluentIcons.bookmark_24_filled
                      : FluentIcons.add_24_regular,
                  color: isBookmarked ? CineStreamTheme.primary : Colors.white,
                  size: 18,
                ),
                label: Text(isBookmarked ? 'In My List' : 'My List'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white38),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Genres Chips
        if (details.genres.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: CineStreamConstants.spacing16,
              vertical: CineStreamConstants.spacing4,
            ),
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              children: details.genres.map((g) {
                return Chip(
                  label: Text(
                    g.name,
                    style: const TextStyle(fontSize: 11, color: Colors.white),
                  ),
                  backgroundColor: CineStreamTheme.card,
                  side: BorderSide.none,
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                );
              }).toList(),
            ),
          ),

        // Overview
        if (details.overview.isNotEmpty)
          Padding(
            padding: const EdgeInsets.all(CineStreamConstants.spacing16),
            child: Text(
              details.overview,
              style: const TextStyle(
                fontSize: 13,
                color: CineStreamTheme.textSecondary,
                height: 1.45,
              ),
            ),
          ),

        // TV Seasons & Episodes Browser
        if (details.isTv && details.seasons.isNotEmpty) ...[
          _buildTvSeasonsSection(context, details),
        ],

        // Cast Members Row
        if (details.cast.isNotEmpty) ...[
          const Padding(
            padding: EdgeInsets.symmetric(
              horizontal: CineStreamConstants.spacing16,
              vertical: CineStreamConstants.spacing8,
            ),
            child: Text(
              'Top Cast',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          SizedBox(
            height: 120,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(
                horizontal: CineStreamConstants.spacing16,
              ),
              scrollDirection: Axis.horizontal,
              itemCount: details.cast.take(12).length,
              separatorBuilder: (_, __) => const SizedBox(width: 14),
              itemBuilder: (context, index) {
                final member = details.cast[index];
                return SizedBox(
                  width: 75,
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: CineStreamTheme.card,
                        backgroundImage: member.profilePath != null
                            ? NetworkImage(
                                CineStreamUtils.resolvePosterUrl(
                                      member.profilePath,
                                      size: 'w185',
                                    ) ??
                                    '',
                              )
                            : null,
                        child: member.profilePath == null
                            ? const Icon(
                                FluentIcons.person_24_regular,
                                color: Colors.white54,
                              )
                            : null,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        member.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        member.character,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 10,
                          color: CineStreamTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: CineStreamConstants.spacing16),
        ],

        // Similar Titles Shelf
        if (details.similar.isNotEmpty) ...[
          _buildRelatedShelf(
            context,
            title: 'More Like This',
            movies: isKids
                ? details.similar.where((m) => !m.adult).toList()
                : details.similar,
          ),
        ],

        // Recommendations Shelf
        if (details.recommendations.isNotEmpty) ...[
          _buildRelatedShelf(
            context,
            title: 'Recommended For You',
            movies: isKids
                ? details.recommendations.where((m) => !m.adult).toList()
                : details.recommendations,
          ),
        ],

        const SizedBox(height: CineStreamConstants.spacing32),
      ],
    );
  }

  Widget _buildTvSeasonsSection(
    BuildContext context,
    MediaDetailsEntity details,
  ) {
    final validSeasons =
        details.seasons.where((s) => s.seasonNumber > 0).toList();
    if (validSeasons.isEmpty) return const SizedBox.shrink();

    final seasonEpisodesAsync = ref.watch(
      tvSeasonDetailsFamilyProvider(
        (tvId: details.id, seasonNumber: _selectedSeasonNumber),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: CineStreamConstants.spacing16,
            vertical: CineStreamConstants.spacing8,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Episodes',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              // Season dropdown
              DropdownButton<int>(
                value: _selectedSeasonNumber,
                dropdownColor: CineStreamTheme.card,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
                underline: const SizedBox.shrink(),
                items: validSeasons.map((s) {
                  return DropdownMenuItem<int>(
                    value: s.seasonNumber,
                    child: Text('Season ${s.seasonNumber}'),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _selectedSeasonNumber = val);
                  }
                },
              ),
            ],
          ),
        ),
        seasonEpisodesAsync.when(
          data: (seasonData) => _buildEpisodeList(context, seasonData.episodes, details),
          loading: () => const Padding(
            padding: EdgeInsets.all(24),
            child: Center(
              child: CircularProgressIndicator(color: CineStreamTheme.primary),
            ),
          ),
          error: (_, __) => const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Failed to load episodes for this season.',
              style: TextStyle(color: CineStreamTheme.textMuted),
            ),
          ),
        ),
        const SizedBox(height: CineStreamConstants.spacing16),
      ],
    );
  }

  Widget _buildEpisodeList(
    BuildContext context,
    List<TvEpisodeEntity> episodes,
    MediaDetailsEntity details,
  ) {
    if (episodes.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          'No episode details available.',
          style: TextStyle(color: CineStreamTheme.textMuted),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(
        horizontal: CineStreamConstants.spacing16,
      ),
      itemCount: episodes.length,
      separatorBuilder: (_, __) =>
          const Divider(color: Colors.white12, height: 24),
      itemBuilder: (context, index) {
        final ep = episodes[index];
        final stillUrl = CineStreamUtils.resolveBackdropUrl(ep.stillPath) ??
            CineStreamUtils.resolvePosterUrl(details.posterPath);

        return InkWell(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => CineStreamPlayerPage(
                  tmdbId: details.id,
                  title: details.title,
                  isTv: true,
                  season: ep.seasonNumber,
                  episode: ep.episodeNumber,
                  movie: details.toMovieEntity(),
                  episodes: episodes,
                ),
              ),
            );
          },
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Episode Thumbnail
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 110,
                    height: 65,
                    child: MoviePosterImage(
                      imageUrl: stillUrl,
                      borderRadius: CineStreamConstants.borderRadiusSm,
                    ),
                  ),
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.6),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      FluentIcons.play_24_filled,
                      color: Colors.white,
                      size: 14,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: CineStreamConstants.spacing12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${ep.episodeNumber}. ${ep.name}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (ep.runtimeMinutes != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        '${ep.runtimeMinutes}m',
                        style: const TextStyle(
                          fontSize: 11,
                          color: CineStreamTheme.textMuted,
                        ),
                      ),
                    ],
                    if (ep.overview.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        ep.overview,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: CineStreamTheme.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRelatedShelf(
    BuildContext context, {
    required String title,
    required List<MovieEntity> movies,
  }) {
    if (movies.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: CineStreamConstants.spacing16,
            vertical: CineStreamConstants.spacing8,
          ),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        SizedBox(
          height: 190,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(
              horizontal: CineStreamConstants.spacing16,
            ),
            scrollDirection: Axis.horizontal,
            itemCount: movies.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final item = movies[index];
              return SizedBox(
                width: 115,
                child: MovieCard(
                  movie: item,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => CineStreamDetailsPage(
                          movieId: item.id,
                          mediaType: item.mediaType,
                          movie: item,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
        const SizedBox(height: CineStreamConstants.spacing16),
      ],
    );
  }

  Widget _buildFallbackOrLoading({bool isLoading = false}) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: CineStreamTheme.primary),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildFallbackOrError(Object error) {
    return Center(
      child: MovieErrorWidget(
        error: error,
        onRetry: () {
          ref.invalidate(
            mediaDetailsFamilyProvider(
              (id: _resolvedId, mediaType: _resolvedMediaType),
            ),
          );
        },
      ),
    );
  }

  Widget _buildKidsRestrictedNotice(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              FluentIcons.shield_error_24_regular,
              size: 64,
              color: CineStreamTheme.primary,
            ),
            const SizedBox(height: 16),
            const Text(
              'Content Restricted in Kids Mode',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            const Text(
              'This title is not suitable for young viewers according to content guidelines and active profile restrictions.',
              style: TextStyle(
                fontSize: 14,
                color: CineStreamTheme.textSecondary,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: CineStreamTheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              icon: const Icon(FluentIcons.home_24_regular),
              label: const Text('Back to Home'),
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(CineStreamRoutes.home);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
