import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:soundwave/movies/core/constants/cinestream_constants.dart';
import 'package:soundwave/movies/core/errors/cinestream_exceptions.dart';
import 'package:soundwave/movies/core/network/cache_manager.dart';
import 'package:soundwave/movies/core/theme/cinestream_theme.dart';
import 'package:soundwave/movies/core/utils/cinestream_utils.dart';
import 'package:soundwave/movies/data/models/movie_model.dart';
import 'package:soundwave/movies/data/models/paginated_movies_model.dart';
import 'package:soundwave/movies/data/models/user_profile_model.dart';
import 'package:soundwave/movies/domain/entities/movie_entity.dart';
import 'package:soundwave/movies/domain/entities/paginated_movies.dart';
import 'package:soundwave/movies/domain/entities/playback_item.dart';
import 'package:soundwave/movies/domain/entities/user_profile.dart';
import 'package:soundwave/movies/domain/repositories/movie_repository.dart';
import 'package:soundwave/movies/domain/usecases/get_popular_movies.dart';
import 'package:soundwave/movies/domain/usecases/get_trending_movies.dart';
import 'package:soundwave/movies/domain/usecases/search_movies.dart';
import 'package:soundwave/movies/models/movie.dart';
import 'package:soundwave/movies/routing/cinestream_routes.dart';
import 'package:soundwave/movies/services/firebase_service.dart';
import 'package:soundwave/movies/services/storage_service.dart';

class _FakeMovieRepository implements MovieRepository {
  final List<MovieEntity> sampleMovies = [
    const MovieEntity(
      id: 101,
      title: 'Inception',
      overview: 'Dream within a dream',
      posterPath: '/inception.jpg',
      backdropPath: '/inception_bg.jpg',
      releaseDate: '2010-07-16',
      rating: 8.8,
    ),
    const MovieEntity(
      id: 102,
      title: 'Interstellar',
      overview: 'Space journey',
      posterPath: '/interstellar.jpg',
      backdropPath: '/interstellar_bg.jpg',
      releaseDate: '2014-11-07',
      rating: 8.6,
    ),
  ];

  @override
  Future<PaginatedMovies> getTrendingMovies({int page = 1, bool forceRefresh = false}) async {
    return PaginatedMovies(
      page: page,
      totalPages: 5,
      totalResults: 10,
      movies: sampleMovies,
    );
  }

  @override
  Future<PaginatedMovies> getPopularMovies({int page = 1, bool forceRefresh = false}) async {
    return PaginatedMovies(
      page: page,
      totalPages: 3,
      totalResults: 6,
      movies: sampleMovies,
    );
  }

  @override
  Future<PaginatedMovies> searchMovies(String query, {int page = 1, bool forceRefresh = false}) async {
    final filtered = sampleMovies
        .where((m) => m.title.toLowerCase().contains(query.toLowerCase()))
        .toList();
    return PaginatedMovies(
      page: page,
      totalPages: 1,
      totalResults: filtered.length,
      movies: filtered,
    );
  }

  @override
  Future<MovieEntity> getMovieDetails(int movieId, {bool forceRefresh = false}) async {
    return sampleMovies.firstWhere((m) => m.id == movieId);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('CineStream — Open-Access Architecture & Local Profiles Tests', () {
    test('1. CineStream Material 3 Dark Theme Colors match specifications', () {
      expect(CineStreamTheme.background, const Color(0xFF080808));
      expect(CineStreamTheme.surface, const Color(0xFF141414));
      expect(CineStreamTheme.card, const Color(0xFF202020));
      expect(CineStreamTheme.primary, const Color(0xFFE50914));
      expect(CineStreamTheme.textPrimary, const Color(0xFFFFFFFF));
      expect(CineStreamTheme.textSecondary, const Color(0xFFB3B3B3));

      final theme = CineStreamTheme.darkTheme;
      expect(theme.brightness, Brightness.dark);
      expect(theme.scaffoldBackgroundColor, const Color(0xFF080808));
      expect(theme.colorScheme.primary, const Color(0xFFE50914));
      expect(theme.colorScheme.surface, const Color(0xFF141414));
    });

    test('2. CineStream Constants define consistent spacing and radius values', () {
      expect(CineStreamConstants.spacing8, 8);
      expect(CineStreamConstants.spacing16, 16);
      expect(CineStreamConstants.spacing24, 24);
      expect(CineStreamConstants.radiusSm, 8);
      expect(CineStreamConstants.radiusMd, 12);
      expect(CineStreamConstants.fallbackMovieImages, isNotEmpty);
    });

    test('3. CineStreamUtils correctly formats rating, dates, duration and URLs', () {
      expect(CineStreamUtils.formatReleaseYear('2024-05-12'), '2024');
      expect(CineStreamUtils.formatReleaseYear(''), 'TBA');
      expect(CineStreamUtils.formatReleaseYear(null), 'TBA');

      expect(CineStreamUtils.formatRating(8.65), '8.7');
      expect(CineStreamUtils.formatRating(0), 'NR');

      expect(CineStreamUtils.formatDuration(169), '2h 49m');
      expect(CineStreamUtils.formatDuration(60), '1h');
      expect(CineStreamUtils.formatDuration(45), '45m');

      expect(
        CineStreamUtils.resolvePosterUrl('/test.jpg'),
        'https://image.tmdb.org/t/p/w500/test.jpg',
      );
      expect(
        CineStreamUtils.resolveBackdropUrl('/backdrop.jpg'),
        'https://image.tmdb.org/t/p/w780/backdrop.jpg',
      );
      expect(CineStreamUtils.resolvePosterUrl(null), isNull);
    });

    test('4. MovieModel and PaginatedMoviesModel JSON parsing and serialization', () {
      final json = {
        'id': 550,
        'title': 'Fight Club',
        'overview': 'An insomniac office worker...',
        'poster_path': '/fight_club.jpg',
        'backdrop_path': '/fight_club_bg.jpg',
        'release_date': '1999-10-15',
        'vote_average': 8.433,
        'genre_ids': [18, 53],
        'popularity': 61.4,
        'vote_count': 26000,
        'adult': false,
      };

      final model = MovieModel.fromJson(json);
      expect(model.id, 550);
      expect(model.title, 'Fight Club');
      expect(model.rating, closeTo(8.433, 0.001));
      expect(model.genreIds, [18, 53]);

      final serialized = model.toJson();
      expect(serialized['id'], 550);
      expect(serialized['title'], 'Fight Club');
      expect(serialized['vote_average'], closeTo(8.433, 0.001));

      final paginatedJson = {
        'page': 2,
        'total_pages': 10,
        'total_results': 200,
        'results': [json],
      };

      final paginated = PaginatedMoviesModel.fromJson(paginatedJson);
      expect(paginated.page, 2);
      expect(paginated.totalPages, 10);
      expect(paginated.totalResults, 200);
      expect(paginated.movies.length, 1);
      expect(paginated.hasMore, isTrue);
    });

    test('5. Backward compatibility with legacy Movie class and toEntity/fromEntity', () {
      const legacy = Movie(
        id: 777,
        title: 'Legacy Movie',
        overview: 'Some overview',
        posterPath: '/legacy.jpg',
        backdropPath: null,
        releaseDate: '2022-01-01',
        rating: 7.5,
      );

      final entity = legacy.toEntity();
      expect(entity.id, 777);
      expect(entity.title, 'Legacy Movie');

      final reconstructed = Movie.fromEntity(entity);
      expect(reconstructed.id, 777);
      expect(reconstructed.title, 'Legacy Movie');
    });

    test('6. InMemoryTmdbCache respects TTL, hit, miss, and clear', () async {
      final cache = InMemoryTmdbCache(defaultTtl: const Duration(seconds: 1));
      expect(await cache.get('key1'), isNull);

      await cache.set('key1', {'data': 123});
      expect(await cache.has('key1'), isTrue);
      expect(await cache.get('key1'), {'data': 123});

      await cache.remove('key1');
      expect(await cache.get('key1'), isNull);

      await cache.set('key2', 'cached_value', ttl: const Duration(milliseconds: 10));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(await cache.get('key2'), isNull);
    });

    test('7. Typed exceptions correctly map from DioException types and status codes', () {
      final requestOptions = RequestOptions(path: '/trending');

      final authError = TmdbException.fromDioException(
        DioException(
          requestOptions: requestOptions,
          response: Response(
            requestOptions: requestOptions,
            statusCode: 401,
            data: {'status_message': 'Invalid API key'},
          ),
          type: DioExceptionType.badResponse,
        ),
      );
      expect(authError, isA<TmdbAuthException>());
      expect(authError.statusCode, 401);

      final notFoundError = TmdbException.fromDioException(
        DioException(
          requestOptions: requestOptions,
          response: Response(requestOptions: requestOptions, statusCode: 404),
          type: DioExceptionType.badResponse,
        ),
      );
      expect(notFoundError, isA<TmdbNotFoundException>());

      final timeoutError = TmdbException.fromDioException(
        DioException(
          requestOptions: requestOptions,
          type: DioExceptionType.connectionTimeout,
        ),
      );
      expect(timeoutError, isA<TmdbTimeoutException>());

      final netError = TmdbException.fromDioException(
        DioException(
          requestOptions: requestOptions,
          type: DioExceptionType.connectionError,
        ),
      );
      expect(netError, isA<TmdbNetworkException>());
    });

    test('8. Use cases execute successfully against MovieRepository contract', () async {
      final repo = _FakeMovieRepository();
      final getTrending = GetTrendingMoviesUseCase(repo);
      final getPopular = GetPopularMoviesUseCase(repo);
      final search = SearchMoviesUseCase(repo);

      final trending = await getTrending();
      expect(trending.movies.length, 2);
      expect(trending.movies.first.title, 'Inception');

      final popular = await getPopular();
      expect(popular.movies.length, 2);

      final searchResult = await search('Inter');
      expect(searchResult.movies.length, 1);
      expect(searchResult.movies.first.title, 'Interstellar');

      final emptySearch = await search('   ');
      expect(emptySearch.movies.length, 2);
    });

    test('9. CineStream is completely open-access: Firebase Auth is disabled', () {
      expect(CineStreamFirebaseService.isAuthenticationRequired, isFalse);
      const service = CineStreamFirebaseServiceImpl();
      expect(service.isInitialized, isFalse);
      expect(service.currentUserId, isNull);
    });

    test('10. UserProfile domain entity and UserProfileModel JSON serialization', () {
      const profile = UserProfile(
        id: 'p_101',
        name: 'Family',
        avatarIndex: 1,
        isKidsMode: true,
      );
      expect(profile.isKidsMode, isTrue);

      final model = UserProfileModel.fromEntity(profile);
      final json = model.toJson();
      expect(json['id'], 'p_101');
      expect(json['name'], 'Family');
      expect(json['isKidsMode'], isTrue);

      final restored = UserProfileModel.fromJson(json);
      expect(restored.id, 'p_101');
      expect(restored.name, 'Family');
      expect(restored.isKidsMode, isTrue);
    });

    test('11. Local Storage Service manages Profiles, Watchlist, and Continue Watching without Auth', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final storage = CineStreamStorageService(preferences: prefs);

      // Verify default profiles are seeded
      final profiles = await storage.getProfiles();
      expect(profiles, isNotEmpty);
      expect(profiles.any((p) => p.isKidsMode), isTrue);

      // Verify active profile
      final active = await storage.getActiveProfile();
      expect(active.id, 'profile_main');

      // Test Watchlist operations
      const testMovie = MovieEntity(
        id: 999,
        title: 'Watchlist Movie',
        overview: 'Sample',
        releaseDate: '2023',
        rating: 7.9,
      );

      expect(await storage.isInWatchlist(active.id, 999), isFalse);
      await storage.addToWatchlist(active.id, testMovie);
      expect(await storage.isInWatchlist(active.id, 999), isTrue);

      final watchlist = await storage.getWatchlist(active.id);
      expect(watchlist.length, 1);
      expect(watchlist.first.title, 'Watchlist Movie');

      await storage.removeFromWatchlist(active.id, 999);
      expect(await storage.isInWatchlist(active.id, 999), isFalse);

      // Test Continue Watching operations
      final playback = PlaybackItem(
        movie: testMovie,
        progress: 0.5,
        position: const Duration(minutes: 60),
        duration: const Duration(minutes: 120),
        lastWatched: DateTime.now(),
      );

      await storage.updateContinueWatching(active.id, playback);
      final continueWatching = await storage.getContinueWatching(active.id);
      expect(continueWatching.length, 1);
      expect(continueWatching.first.progress, 0.5);

      await storage.removeContinueWatching(active.id, 999);
      expect((await storage.getContinueWatching(active.id)).isEmpty, isTrue);
    });

    test('12. CineStreamRoutes are isolated and redirect sign-in to open-access home', () {
      expect(CineStreamRoutes.landing, '/movies');
      expect(CineStreamRoutes.signIn, '/movies/sign-in');
      expect(CineStreamRoutes.profiles, '/movies/profiles');
      expect(CineStreamRoutes.home, '/movies/home');
      expect(CineStreamRoutes.details, '/movies/details');
      expect(CineStreamRoutes.player, '/movies/player');
      expect(CineStreamRoutes.episodes, '/movies/episodes');
      expect(CineStreamRoutes.downloads, '/movies/downloads');

      final routes = CineStreamRoutes.getRoutes();
      expect(routes.length, greaterThanOrEqualTo(8));
    });
  });
}
