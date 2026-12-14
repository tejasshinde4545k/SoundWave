import 'package:soundwave/movies/core/utils/cinestream_utils.dart';
import 'package:soundwave/movies/domain/entities/movie_entity.dart';
import 'package:soundwave/movies/domain/entities/playback_item.dart';
import 'package:soundwave/movies/domain/entities/user_profile.dart';
import 'package:soundwave/movies/domain/repositories/movie_repository.dart';

/// Local-First Rule-Based Recommendation Engine for CineStream.
///
/// ALGORITHM SPECIFICATION:
/// 1. Profile Isolation: Operates solely on the active [UserProfile]'s local data.
/// 2. Profile Genre Affinities: Derives weighted genre frequency scores from:
///    - User-configured preferred genres (weight 3x).
///    - Watchlist items (weight 2x).
///    - Playback / Continue Watching history (weight 1x).
/// 3. De-duplication & Exclusion: Filters out any media ID that the user has
///    already watched (progress >= 90%) or currently has in active Continue Watching.
/// 4. Kids Mode Guard: If active profile has [UserProfile.isKidsMode] == true,
///    strictly discards any adult or mature certification content.
/// 5. Cold-Start Fallback: When local history is empty, falls back seamlessly to
///    TMDB top-rated and trending titles so the user always receives valid shelves.
class CineStreamRecommendationEngine {
  const CineStreamRecommendationEngine({required this.repository});

  final MovieRepository repository;

  /// Generates "Recommended For You" based on weighted genre affinities.
  Future<List<MovieEntity>> getPersonalizedRecommendations({
    required UserProfile profile,
    required List<MovieEntity> watchlist,
    required List<PlaybackItem> continueWatching,
    required List<PlaybackItem> history,
  }) async {
    // 1. Calculate top preferred genres
    final genreScores = <int, int>{};

    // User selected preferences (weight 3)
    for (final genreId in profile.preferredGenreIds) {
      genreScores[genreId] = (genreScores[genreId] ?? 0) + 3;
    }

    // Watchlist affinities (weight 2)
    for (final item in watchlist) {
      for (final g in item.genreIds) {
        genreScores[g] = (genreScores[g] ?? 0) + 2;
      }
    }

    // History affinities (weight 1)
    for (final item in history) {
      for (final g in item.movie.genreIds) {
        genreScores[g] = (genreScores[g] ?? 0) + 1;
      }
    }

    // Determine top 2 genre IDs
    final sortedGenres = genreScores.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topGenreIds = sortedGenres.map((e) => e.key).take(2).toList();

    // Excluded IDs (already watched / in history)
    final excludedIds = <int>{
      ...history.map((h) => h.movie.id),
      ...continueWatching.map((c) => c.movie.id),
    };

    final candidatePool = <MovieEntity>[];

    if (topGenreIds.isNotEmpty) {
      // Fetch discover candidates for top genres
      for (final genreId in topGenreIds) {
        try {
          final res = await repository.discoverMoviesByGenre(genreId);
          candidatePool.addAll(res.movies);
        } catch (_) {}
      }
    }

    // Fallback if candidate pool is too small
    if (candidatePool.length < 5) {
      try {
        final topRated = await repository.getTopRatedMovies();
        candidatePool.addAll(topRated.movies);
      } catch (_) {}
    }

    // Filter by exclusions and Kids Mode
    final seen = <int>{};
    final filtered = <MovieEntity>[];

    for (final movie in candidatePool) {
      if (profile.isKidsMode &&
          !CineStreamUtils.isSuitableForKids(
            adult: movie.adult,
            genreIds: movie.genreIds,
          )) {
        continue;
      }
      if (excludedIds.contains(movie.id)) continue;
      if (seen.add(movie.id)) {
        filtered.add(movie);
      }
    }

    return filtered.take(15).toList();
  }

  /// Generates "Because You Watched {title}" based on the most recently watched movie.
  Future<({String sourceTitle, List<MovieEntity> recommendations})?>
      getBecauseYouWatched({
    required UserProfile profile,
    required List<PlaybackItem> history,
  }) async {
    if (history.isEmpty) return null;

    final latestItem = history.first;
    try {
      final details = await repository.getMediaDetails(
        latestItem.movie.id,
        mediaType: latestItem.movie.mediaType,
      );

      var recs = details.recommendations.isNotEmpty
          ? details.recommendations
          : details.similar;

      if (profile.isKidsMode) {
        recs = recs
            .where((m) => CineStreamUtils.isSuitableForKids(
                  adult: m.adult,
                  genreIds: m.genreIds,
                ))
            .toList();
      }

      // Exclude self and watched
      final historyIds = history.map((h) => h.movie.id).toSet();
      recs = recs.where((m) => !historyIds.contains(m.id)).toList();

      if (recs.isEmpty) return null;
      return (sourceTitle: latestItem.movie.title, recommendations: recs);
    } catch (_) {
      return null;
    }
  }

  /// Generates "Discover Something New" by targeting genres the user hasn't watched yet.
  Future<List<MovieEntity>> getDiscoverSomethingNew({
    required UserProfile profile,
    required List<PlaybackItem> history,
  }) async {
    final watchedGenreIds = history.expand((h) => h.movie.genreIds).toSet();

    // Standard genres (e.g. Animation: 16, Documentary: 99, Sci-Fi: 878, Comedy: 35, Mystery: 9648)
    const discoveryPool = [878, 16, 99, 35, 9648, 10751];
    final freshGenres =
        discoveryPool.where((g) => !watchedGenreIds.contains(g)).toList();
    final targetGenre = freshGenres.isNotEmpty ? freshGenres.first : 878;

    try {
      final res = await repository.discoverMoviesByGenre(targetGenre);
      var safe = res.movies;
      if (profile.isKidsMode) {
        safe = safe
            .where((m) => CineStreamUtils.isSuitableForKids(
                  adult: m.adult,
                  genreIds: m.genreIds,
                ))
            .toList();
      }
      return safe.take(12).toList();
    } catch (_) {
      return const [];
    }
  }
}
