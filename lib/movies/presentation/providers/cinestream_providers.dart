import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soundwave/movies/core/network/api_client.dart';
import 'package:soundwave/movies/core/network/cache_manager.dart';
import 'package:soundwave/movies/core/utils/cinestream_utils.dart';
import 'package:soundwave/movies/data/datasources/tmdb_remote_data_source.dart';
import 'package:soundwave/movies/data/repositories/movie_repository_impl.dart';
import 'package:soundwave/movies/domain/entities/genre_entity.dart';
import 'package:soundwave/movies/domain/entities/media_details_entity.dart';
import 'package:soundwave/movies/domain/entities/movie_entity.dart';
import 'package:soundwave/movies/domain/entities/paginated_movies.dart';
import 'package:soundwave/movies/domain/entities/playback_item.dart';
import 'package:soundwave/movies/domain/entities/tv_season_entity.dart';
import 'package:soundwave/movies/domain/entities/user_profile.dart';
import 'package:soundwave/movies/domain/repositories/movie_repository.dart';
import 'package:soundwave/movies/domain/usecases/get_popular_movies.dart';
import 'package:soundwave/movies/domain/usecases/get_trending_movies.dart';
import 'package:soundwave/movies/domain/usecases/search_movies.dart';
import 'package:soundwave/movies/services/recommendations/recommendation_engine.dart';
import 'package:soundwave/movies/services/storage_service.dart';
import 'package:soundwave/movies/services/tmdb_service.dart';

// --- Core & Infrastructure Providers ---

/// Cache provider for TMDB requests.
final tmdbCacheProvider = Provider<TmdbCache>((ref) {
  return PersistentTmdbCache();
});

/// Central ApiClient provider.
final apiClientProvider = Provider<ApiClient>((ref) {
  final cache = ref.watch(tmdbCacheProvider);
  final client = ApiClient(cache: cache);
  ref.onDispose(client.dispose);
  return client;
});

/// Storage service provider.
final cineStreamStorageServiceProvider = Provider<CineStreamStorageService>((ref) {
  return CineStreamStorageService();
});

// --- Data Layer Providers ---

/// TMDB Remote Data Source provider.
final tmdbRemoteDataSourceProvider = Provider<TmdbRemoteDataSource>((ref) {
  final client = ref.watch(apiClientProvider);
  return TmdbRemoteDataSourceImpl(client: client);
});

/// TMDB Service provider.
final tmdbServiceProvider = Provider<TmdbService>((ref) {
  final client = ref.watch(apiClientProvider);
  final dataSource = ref.watch(tmdbRemoteDataSourceProvider);
  return TmdbService(
    apiClient: client,
    remoteDataSource: dataSource,
  );
});

/// Movie Repository provider.
final movieRepositoryProvider = Provider<MovieRepository>((ref) {
  final dataSource = ref.watch(tmdbRemoteDataSourceProvider);
  return MovieRepositoryImpl(remoteDataSource: dataSource);
});

// --- Domain Use Case Providers ---

/// GetTrendingMovies use case provider.
final getTrendingMoviesUseCaseProvider = Provider<GetTrendingMoviesUseCase>((ref) {
  final repository = ref.watch(movieRepositoryProvider);
  return GetTrendingMoviesUseCase(repository);
});

/// GetPopularMovies use case provider.
final getPopularMoviesUseCaseProvider = Provider<GetPopularMoviesUseCase>((ref) {
  final repository = ref.watch(movieRepositoryProvider);
  return GetPopularMoviesUseCase(repository);
});

/// SearchMovies use case provider.
final searchMoviesUseCaseProvider = Provider<SearchMoviesUseCase>((ref) {
  final repository = ref.watch(movieRepositoryProvider);
  return SearchMoviesUseCase(repository);
});

// --- Local User Profile & State Notifiers (No Auth Required) ---

/// Notifier managing local user profiles.
class ProfilesListNotifier extends Notifier<List<UserProfile>> {
  @override
  List<UserProfile> build() {
    _loadProfiles();
    return CineStreamStorageService.defaultProfiles;
  }

  Future<void> _loadProfiles() async {
    final storage = ref.read(cineStreamStorageServiceProvider);
    final profiles = await storage.getProfiles();
    state = profiles;
  }

  Future<void> addProfile(
    String name, {
    int avatarIndex = 0,
    bool isKidsMode = false,
  }) async {
    final newProfile = UserProfile(
      id: 'profile_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      avatarIndex: avatarIndex,
      isKidsMode: isKidsMode,
    );
    final updated = [...state, newProfile];
    state = updated;
    final storage = ref.read(cineStreamStorageServiceProvider);
    await storage.saveProfiles(updated);
  }

  Future<void> updateProfile(UserProfile updatedProfile) async {
    final updated =
        state.map((p) => p.id == updatedProfile.id ? updatedProfile : p).toList();
    state = updated;
    final storage = ref.read(cineStreamStorageServiceProvider);
    await storage.saveProfiles(updated);

    final active = ref.read(activeProfileProvider);
    if (active.id == updatedProfile.id) {
      ref.read(activeProfileProvider.notifier).syncProfile(updatedProfile);
    }
  }

  Future<void> deleteProfile(String profileId) async {
    if (state.length <= 1) return;
    final updated = state.where((p) => p.id != profileId).toList();
    state = updated;
    final storage = ref.read(cineStreamStorageServiceProvider);
    await storage.saveProfiles(updated);

    final active = ref.read(activeProfileProvider);
    if (active.id == profileId) {
      await ref.read(activeProfileProvider.notifier).selectProfile(updated.first);
    }
  }
}

final profilesListProvider =
    NotifierProvider<ProfilesListNotifier, List<UserProfile>>(ProfilesListNotifier.new);

/// Notifier managing the active profile.
class ActiveProfileNotifier extends Notifier<UserProfile> {
  @override
  UserProfile build() {
    _loadActive();
    return CineStreamStorageService.defaultProfiles.first;
  }

  Future<void> _loadActive() async {
    final storage = ref.read(cineStreamStorageServiceProvider);
    final active = await storage.getActiveProfile();
    state = active;
  }

  Future<void> selectProfile(UserProfile profile) async {
    state = profile;
    final storage = ref.read(cineStreamStorageServiceProvider);
    await storage.setActiveProfileId(profile.id);
    await storage.setActiveProfileName(profile.name);
  }

  void syncProfile(UserProfile profile) {
    state = profile;
  }

  Future<void> toggleKidsMode() async {
    final updated = state.copyWith(isKidsMode: !state.isKidsMode);
    await selectProfile(updated);
    await ref.read(profilesListProvider.notifier).updateProfile(updated);
  }
}

final activeProfileProvider =
    NotifierProvider<ActiveProfileNotifier, UserProfile>(ActiveProfileNotifier.new);

/// Provider checking whether the current active profile is in Kids Mode.
final isKidsModeProvider = Provider<bool>((ref) {
  return ref.watch(activeProfileProvider).isKidsMode;
});

// --- Local Watchlist Notifier ---

/// Notifier managing the current profile's watchlist locally.
class WatchlistNotifier extends Notifier<List<MovieEntity>> {
  @override
  List<MovieEntity> build() {
    final activeProfile = ref.watch(activeProfileProvider);
    _loadWatchlist(activeProfile.id);
    return const [];
  }

  Future<void> _loadWatchlist(String profileId) async {
    final storage = ref.read(cineStreamStorageServiceProvider);
    final list = await storage.getWatchlist(profileId);
    state = list;
  }

  Future<void> toggleWatchlist(MovieEntity movie) async {
    final activeProfile = ref.read(activeProfileProvider);
    final storage = ref.read(cineStreamStorageServiceProvider);
    final exists = state.any((m) => m.id == movie.id);

    if (exists) {
      state = state.where((m) => m.id != movie.id).toList();
      await storage.removeFromWatchlist(activeProfile.id, movie.id);
    } else {
      state = [movie, ...state];
      await storage.addToWatchlist(activeProfile.id, movie);
    }
  }

  bool isBookmarked(int movieId) {
    return state.any((m) => m.id == movieId);
  }
}

final watchlistProvider =
    NotifierProvider<WatchlistNotifier, List<MovieEntity>>(WatchlistNotifier.new);

// --- Local Continue Watching Notifier ---

/// Notifier managing continue watching items for the active profile.
class ContinueWatchingNotifier extends Notifier<List<PlaybackItem>> {
  @override
  List<PlaybackItem> build() {
    final activeProfile = ref.watch(activeProfileProvider);
    _loadContinueWatching(activeProfile.id);
    return const [];
  }

  Future<void> _loadContinueWatching(String profileId) async {
    final storage = ref.read(cineStreamStorageServiceProvider);
    final items = await storage.getContinueWatching(profileId);
    state = items;
  }

  Future<void> recordProgress({
    required MovieEntity movie,
    required double progress,
    required Duration position,
    required Duration duration,
  }) async {
    final activeProfile = ref.read(activeProfileProvider);
    final storage = ref.read(cineStreamStorageServiceProvider);

    final item = PlaybackItem(
      movie: movie,
      progress: progress.clamp(0.0, 1.0),
      position: position,
      duration: duration,
      lastWatched: DateTime.now(),
    );

    final filtered = state.where((p) => p.movie.id != movie.id).toList();
    state = [item, ...filtered];

    await storage.updateContinueWatching(activeProfile.id, item);
    await storage.recordPlaybackHistory(activeProfile.id, item);
  }

  Future<void> remove(int movieId) async {
    final activeProfile = ref.read(activeProfileProvider);
    final storage = ref.read(cineStreamStorageServiceProvider);
    state = state.where((p) => p.movie.id != movieId).toList();
    await storage.removeContinueWatching(activeProfile.id, movieId);
  }
}

final continueWatchingProvider =
    NotifierProvider<ContinueWatchingNotifier, List<PlaybackItem>>(
  ContinueWatchingNotifier.new,
);

// --- Local Playback History Notifier ---

class PlaybackHistoryNotifier extends Notifier<List<PlaybackItem>> {
  @override
  List<PlaybackItem> build() {
    final activeProfile = ref.watch(activeProfileProvider);
    _loadHistory(activeProfile.id);
    return const [];
  }

  Future<void> _loadHistory(String profileId) async {
    final storage = ref.read(cineStreamStorageServiceProvider);
    final history = await storage.getPlaybackHistory(profileId);
    state = history;
  }

  Future<void> clearHistory() async {
    final active = ref.read(activeProfileProvider);
    final storage = ref.read(cineStreamStorageServiceProvider);
    await storage.clearProfileHistory(active.id);
    state = const [];
  }
}

final playbackHistoryProvider =
    NotifierProvider<PlaybackHistoryNotifier, List<PlaybackItem>>(
  PlaybackHistoryNotifier.new,
);

// --- Local Recommendation Engine & Providers ---

final recommendationEngineProvider = Provider<CineStreamRecommendationEngine>((ref) {
  final repo = ref.watch(movieRepositoryProvider);
  return CineStreamRecommendationEngine(repository: repo);
});

final personalizedRecommendationsProvider =
    FutureProvider.autoDispose<List<MovieEntity>>((ref) async {
  final engine = ref.watch(recommendationEngineProvider);
  final profile = ref.watch(activeProfileProvider);
  final watchlist = ref.watch(watchlistProvider);
  final continueWatching = ref.watch(continueWatchingProvider);
  final history = ref.watch(playbackHistoryProvider);

  return engine.getPersonalizedRecommendations(
    profile: profile,
    watchlist: watchlist,
    continueWatching: continueWatching,
    history: history,
  );
});

final becauseYouWatchedProvider =
    FutureProvider.autoDispose<({String sourceTitle, List<MovieEntity> recommendations})?>((ref) async {
  final engine = ref.watch(recommendationEngineProvider);
  final profile = ref.watch(activeProfileProvider);
  final history = ref.watch(playbackHistoryProvider);

  return engine.getBecauseYouWatched(
    profile: profile,
    history: history,
  );
});

final discoverSomethingNewProvider =
    FutureProvider.autoDispose<List<MovieEntity>>((ref) async {
  final engine = ref.watch(recommendationEngineProvider);
  final profile = ref.watch(activeProfileProvider);
  final history = ref.watch(playbackHistoryProvider);

  return engine.getDiscoverSomethingNew(
    profile: profile,
    history: history,
  );
});

// --- Advanced Playback Settings Notifiers ---

class AutoplayNextNotifier extends Notifier<bool> {
  @override
  bool build() {
    _load();
    return true;
  }

  Future<void> _load() async {
    final storage = ref.read(cineStreamStorageServiceProvider);
    state = await storage.getAutoplayNextEpisode();
  }

  Future<void> toggle() async {
    final updated = !state;
    state = updated;
    final storage = ref.read(cineStreamStorageServiceProvider);
    await storage.setAutoplayNextEpisode(updated);
  }
}

final autoplayNextProvider =
    NotifierProvider<AutoplayNextNotifier, bool>(AutoplayNextNotifier.new);

class PreferredOrientationNotifier extends Notifier<String> {
  @override
  String build() {
    _load();
    return 'auto';
  }

  Future<void> _load() async {
    final storage = ref.read(cineStreamStorageServiceProvider);
    state = await storage.getPreferredOrientation();
  }

  Future<void> setOrientation(String val) async {
    state = val;
    final storage = ref.read(cineStreamStorageServiceProvider);
    await storage.setPreferredOrientation(val);
  }
}

final preferredOrientationProvider =
    NotifierProvider<PreferredOrientationNotifier, String>(
  PreferredOrientationNotifier.new,
);

class SubtitlesEnabledNotifier extends Notifier<bool> {
  @override
  bool build() {
    _load();
    return false;
  }

  Future<void> _load() async {
    final storage = ref.read(cineStreamStorageServiceProvider);
    state = await storage.getSubtitlesEnabled();
  }

  Future<void> toggle() async {
    final updated = !state;
    state = updated;
    final storage = ref.read(cineStreamStorageServiceProvider);
    await storage.setSubtitlesEnabled(updated);
  }
}

final subtitlesEnabledProvider =
    NotifierProvider<SubtitlesEnabledNotifier, bool>(
  SubtitlesEnabledNotifier.new,
);

// --- Home & Discovery Shelves Providers (Kids Mode filtered) ---

/// Helper function to filter adult content when Kids Mode is active.
PaginatedMovies _filterKids(PaginatedMovies paginated, bool isKids) {
  if (!isKids) return paginated;
  final safe = paginated.movies
      .where((m) => CineStreamUtils.isSuitableForKids(
            adult: m.adult,
            genreIds: m.genreIds,
          ))
      .toList();
  return PaginatedMovies(
    page: paginated.page,
    totalPages: paginated.totalPages,
    totalResults: safe.length,
    movies: safe,
  );
}

/// 1. Trending Movies
final trendingMoviesProvider = FutureProvider.autoDispose<PaginatedMovies>((ref) async {
  final repo = ref.watch(movieRepositoryProvider);
  final isKids = ref.watch(isKidsModeProvider);
  final result = await repo.getTrendingMovies();
  return _filterKids(result, isKids);
});

/// 2. Popular Movies
final popularMoviesProvider = FutureProvider.autoDispose<PaginatedMovies>((ref) async {
  final repo = ref.watch(movieRepositoryProvider);
  final isKids = ref.watch(isKidsModeProvider);
  final result = await repo.getPopularMovies();
  return _filterKids(result, isKids);
});

/// 3. Top-Rated Movies
final topRatedMoviesProvider = FutureProvider.autoDispose<PaginatedMovies>((ref) async {
  final repo = ref.watch(movieRepositoryProvider);
  final isKids = ref.watch(isKidsModeProvider);
  final result = await repo.getTopRatedMovies();
  return _filterKids(result, isKids);
});

/// 4. Now Playing Movies
final nowPlayingMoviesProvider = FutureProvider.autoDispose<PaginatedMovies>((ref) async {
  final repo = ref.watch(movieRepositoryProvider);
  final isKids = ref.watch(isKidsModeProvider);
  final result = await repo.getNowPlayingMovies();
  return _filterKids(result, isKids);
});

/// 5. Upcoming Movies
final upcomingMoviesProvider = FutureProvider.autoDispose<PaginatedMovies>((ref) async {
  final repo = ref.watch(movieRepositoryProvider);
  final isKids = ref.watch(isKidsModeProvider);
  final result = await repo.getUpcomingMovies();
  return _filterKids(result, isKids);
});

/// 6. Trending TV Shows
final trendingTvProvider = FutureProvider.autoDispose<PaginatedMovies>((ref) async {
  final repo = ref.watch(movieRepositoryProvider);
  final isKids = ref.watch(isKidsModeProvider);
  final result = await repo.getTrendingTv();
  return _filterKids(result, isKids);
});

/// 7. Popular TV Shows
final popularTvProvider = FutureProvider.autoDispose<PaginatedMovies>((ref) async {
  final repo = ref.watch(movieRepositoryProvider);
  final isKids = ref.watch(isKidsModeProvider);
  final result = await repo.getPopularTv();
  return _filterKids(result, isKids);
});

/// 8. Top-Rated TV Shows
final topRatedTvProvider = FutureProvider.autoDispose<PaginatedMovies>((ref) async {
  final repo = ref.watch(movieRepositoryProvider);
  final isKids = ref.watch(isKidsModeProvider);
  final result = await repo.getTopRatedTv();
  return _filterKids(result, isKids);
});

// Genre Shelves Providers (TMDB genre IDs: Action: 28, Comedy: 35, Drama: 18, Thriller: 53, Sci-Fi: 878)
final actionMoviesProvider = FutureProvider.autoDispose<PaginatedMovies>((ref) async {
  final repo = ref.watch(movieRepositoryProvider);
  final isKids = ref.watch(isKidsModeProvider);
  final result = await repo.discoverMoviesByGenre(28);
  return _filterKids(result, isKids);
});

final comedyMoviesProvider = FutureProvider.autoDispose<PaginatedMovies>((ref) async {
  final repo = ref.watch(movieRepositoryProvider);
  final isKids = ref.watch(isKidsModeProvider);
  final result = await repo.discoverMoviesByGenre(35);
  return _filterKids(result, isKids);
});

final dramaMoviesProvider = FutureProvider.autoDispose<PaginatedMovies>((ref) async {
  final repo = ref.watch(movieRepositoryProvider);
  final isKids = ref.watch(isKidsModeProvider);
  final result = await repo.discoverMoviesByGenre(18);
  return _filterKids(result, isKids);
});

final thrillerMoviesProvider = FutureProvider.autoDispose<PaginatedMovies>((ref) async {
  final repo = ref.watch(movieRepositoryProvider);
  final isKids = ref.watch(isKidsModeProvider);
  final result = await repo.discoverMoviesByGenre(53);
  return _filterKids(result, isKids);
});

final sciFiMoviesProvider = FutureProvider.autoDispose<PaginatedMovies>((ref) async {
  final repo = ref.watch(movieRepositoryProvider);
  final isKids = ref.watch(isKidsModeProvider);
  final result = await repo.discoverMoviesByGenre(878);
  return _filterKids(result, isKids);
});

// --- Genres Lists Providers ---

final movieGenresProvider = FutureProvider.autoDispose<List<GenreEntity>>((ref) async {
  final repo = ref.watch(movieRepositoryProvider);
  return repo.getMovieGenres();
});

final tvGenresProvider = FutureProvider.autoDispose<List<GenreEntity>>((ref) async {
  final repo = ref.watch(movieRepositoryProvider);
  return repo.getTvGenres();
});

// --- Details & Seasons Family Providers ---

/// Unified media details provider for movie or tv show.
final mediaDetailsFamilyProvider = FutureProvider.autoDispose
    .family<MediaDetailsEntity, ({int id, String mediaType})>((ref, args) async {
  final repo = ref.watch(movieRepositoryProvider);
  return repo.getMediaDetails(args.id, mediaType: args.mediaType);
});

/// TV Season details provider.
final tvSeasonDetailsFamilyProvider = FutureProvider.autoDispose
    .family<TvSeasonEntity, ({int tvId, int seasonNumber})>((ref, args) async {
  final repo = ref.watch(movieRepositoryProvider);
  return repo.getTvSeasonDetails(args.tvId, args.seasonNumber);
});

// --- Search & Filter State Management ---

enum SearchMediaTypeFilter { all, movie, tv }

class SearchFilterState {
  const SearchFilterState({
    this.type = SearchMediaTypeFilter.all,
    this.genreId,
    this.minRating,
  });

  final SearchMediaTypeFilter type;
  final int? genreId;
  final double? minRating;

  SearchFilterState copyWith({
    SearchMediaTypeFilter? type,
    int? genreId,
    double? minRating,
    bool clearGenre = false,
  }) {
    return SearchFilterState(
      type: type ?? this.type,
      genreId: clearGenre ? null : (genreId ?? this.genreId),
      minRating: minRating ?? this.minRating,
    );
  }
}

class SearchFilterNotifier extends Notifier<SearchFilterState> {
  @override
  SearchFilterState build() => const SearchFilterState();

  void setType(SearchMediaTypeFilter type) => state = state.copyWith(type: type);
  void setGenre(int? genreId) => state = state.copyWith(genreId: genreId);
  void clearGenre() => state = state.copyWith(clearGenre: true);
  void setMinRating(double? rating) => state = state.copyWith(minRating: rating);
  void reset() => state = const SearchFilterState();
}

final searchFilterProvider =
    NotifierProvider<SearchFilterNotifier, SearchFilterState>(SearchFilterNotifier.new);

/// Notifier for search input query.
class MovieSearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String query) => state = query;
  void clear() => state = '';
}

final movieSearchQueryProvider =
    NotifierProvider<MovieSearchQueryNotifier, String>(MovieSearchQueryNotifier.new);

/// Notifier managing search history locally for the active profile.
class SearchHistoryNotifier extends Notifier<List<String>> {
  @override
  List<String> build() {
    final active = ref.watch(activeProfileProvider);
    _loadHistory(active.id);
    return const [];
  }

  Future<void> _loadHistory(String profileId) async {
    final storage = ref.read(cineStreamStorageServiceProvider);
    final history = await storage.getSearchHistory(profileId);
    state = history;
  }

  Future<void> addQuery(String query) async {
    final clean = query.trim();
    if (clean.isEmpty) return;
    final active = ref.read(activeProfileProvider);
    final storage = ref.read(cineStreamStorageServiceProvider);
    await storage.addSearchQuery(active.id, clean);
    state = [clean, ...state.where((q) => q.toLowerCase() != clean.toLowerCase())];
  }

  Future<void> removeQuery(String query) async {
    final active = ref.read(activeProfileProvider);
    final storage = ref.read(cineStreamStorageServiceProvider);
    await storage.removeSearchQuery(active.id, query);
    state = state.where((q) => q != query).toList();
  }

  Future<void> clearAll() async {
    final active = ref.read(activeProfileProvider);
    final storage = ref.read(cineStreamStorageServiceProvider);
    await storage.clearSearchHistory(active.id);
    state = const [];
  }
}

final searchHistoryProvider =
    NotifierProvider<SearchHistoryNotifier, List<String>>(SearchHistoryNotifier.new);

/// Complete multi-search provider responding to search query, filters, and Kids Mode.
final searchResultsProvider = FutureProvider.autoDispose<PaginatedMovies>((ref) async {
  final query = ref.watch(movieSearchQueryProvider).trim();
  final filter = ref.watch(searchFilterProvider);
  final repo = ref.watch(movieRepositoryProvider);
  final isKids = ref.watch(isKidsModeProvider);

  PaginatedMovies result;
  if (query.isEmpty) {
    if (filter.genreId != null) {
      result = filter.type == SearchMediaTypeFilter.tv
          ? await repo.discoverTvByGenre(filter.genreId!)
          : await repo.discoverMoviesByGenre(filter.genreId!);
    } else {
      result = filter.type == SearchMediaTypeFilter.tv
          ? await repo.getPopularTv()
          : await repo.getPopularMovies();
    }
  } else {
    switch (filter.type) {
      case SearchMediaTypeFilter.movie:
        result = await repo.searchMovies(query);
      case SearchMediaTypeFilter.tv:
        result = await repo.searchTv(query);
      case SearchMediaTypeFilter.all:
        result = await repo.searchMulti(query);
    }
  }

  var filteredList = result.movies;

  // Apply Kids Mode filter
  if (isKids) {
    filteredList = filteredList
        .where((m) => CineStreamUtils.isSuitableForKids(
              adult: m.adult,
              genreIds: m.genreIds,
            ))
        .toList();
  }

  // Apply Genre filter if set and searching with text
  if (filter.genreId != null && query.isNotEmpty) {
    filteredList =
        filteredList.where((m) => m.genreIds.contains(filter.genreId)).toList();
  }

  // Apply Min Rating filter
  if (filter.minRating != null && filter.minRating! > 0) {
    filteredList =
        filteredList.where((m) => m.rating >= filter.minRating!).toList();
  }

  return PaginatedMovies(
    page: result.page,
    totalPages: result.totalPages,
    totalResults: filteredList.length,
    movies: filteredList,
  );
});

/// Legacy provider for backward compatibility with Phase 1/2 tests.
final movieSearchResultsProvider = searchResultsProvider;
