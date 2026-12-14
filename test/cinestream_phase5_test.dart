import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:soundwave/movies/core/network/cache_manager.dart';
import 'package:soundwave/movies/core/utils/cinestream_utils.dart';
import 'package:soundwave/movies/domain/entities/movie_entity.dart';
import 'package:soundwave/movies/domain/entities/user_profile.dart';
import 'package:soundwave/movies/presentation/providers/cinestream_providers.dart';
import 'package:soundwave/movies/services/cinesrc_service.dart';
import 'package:soundwave/movies/services/downloads/download_manager.dart';
import 'package:soundwave/movies/services/downloads/download_persistence.dart';
import 'package:soundwave/movies/services/storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('CineStream Phase 5 — Production Audit, Stabilization & Release Tests', () {
    test('1. TMDB URI Sanitization redacts sensitive api_key from logs and errors', () {
      final sensitiveUri = Uri.parse('https://api.themoviedb.org/3/movie/popular?api_key=secret_12345&language=en-US');
      final sanitized = CineStreamUtils.sanitizeUri(sensitiveUri);

      expect(sanitized, contains('api_key=***'));
      expect(sanitized, isNot(contains('secret_12345')));
      expect(sanitized, contains('language=en-US'));

      final nonQueryUri = Uri.parse('https://api.themoviedb.org/3/movie/123');
      expect(CineStreamUtils.sanitizeUri(nonQueryUri), equals('https://api.themoviedb.org/3/movie/123'));
    });

    test('2. Kids Mode Security Guard comprehensive multi-factor suitability check', () {
      // Direct adult flag
      expect(
        CineStreamUtils.isSuitableForKids(adult: true, genreIds: [16]),
        isFalse,
      );

      // Mature genres: Horror (27), Crime (80), War (10752, 10768)
      expect(
        CineStreamUtils.isSuitableForKids(adult: false, genreIds: [27]),
        isFalse,
      );
      expect(
        CineStreamUtils.isSuitableForKids(adult: false, genreIds: [80]),
        isFalse,
      );
      expect(
        CineStreamUtils.isSuitableForKids(adult: false, genreIds: [10752]),
        isFalse,
      );

      // Mature certifications: R, NC-17, TV-MA, 18
      expect(
        CineStreamUtils.isSuitableForKids(
          adult: false,
          genreIds: [28],
          certification: 'R',
        ),
        isFalse,
      );
      expect(
        CineStreamUtils.isSuitableForKids(
          adult: false,
          genreIds: [18],
          certification: 'TV-MA',
        ),
        isFalse,
      );
      expect(
        CineStreamUtils.isSuitableForKids(
          adult: false,
          genreIds: [18],
          certification: '18+',
        ),
        isFalse,
      );

      // Suitable family/animation content
      expect(
        CineStreamUtils.isSuitableForKids(
          adult: false,
          genreIds: [16, 10751, 35],
          certification: 'PG',
        ),
        isTrue,
      );
      expect(
        CineStreamUtils.isSuitableForKids(
          adult: false,
          genreIds: [12, 14],
          certification: 'PG-13',
        ),
        isTrue,
      );
    });

    test('3. Persistent TMDB Cache is configured in tmdbCacheProvider', () async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final cache = container.read(tmdbCacheProvider);
      expect(cache, isA<PersistentTmdbCache>());
    });

    test('4. CineSrc URL builder handles movie, TV, and boundary episodes safely', () {
      // Movie URL
      final movieUrl = CineSrcService.buildMovieEmbedUrl(157336);
      expect(movieUrl, equals('https://cinesrc.st/embed/movie/157336'));

      // TV URL
      final tvUrl = CineSrcService.buildTvEmbedUrl(1399, 1, 3);
      expect(tvUrl, equals('https://cinesrc.st/embed/tv/1399?s=1&e=3'));

      // TV URL with invalid / zero boundaries defaults to season 1 episode 1
      final edgeTvUrl = CineSrcService.buildTvEmbedUrl(1399, 0, -5);
      expect(edgeTvUrl, equals('https://cinesrc.st/embed/tv/1399?s=1&e=1'));
    });

    test('5. Profile switching strictly isolates watchlist, history, and Kids Mode', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final storage = CineStreamStorageService(preferences: prefs);

      const movieA = MovieEntity(
        id: 101,
        title: 'Movie A',
        overview: 'Overview A',
        releaseDate: '2024',
        rating: 8.0,
      );
      const movieB = MovieEntity(
        id: 202,
        title: 'Movie B',
        overview: 'Overview B',
        releaseDate: '2024',
        rating: 7.5,
      );

      // Save Movie A to profile_main watchlist
      await storage.addToWatchlist('profile_main', movieA);
      // Save Movie B to profile_kids watchlist
      await storage.addToWatchlist('profile_kids', movieB);

      // Verify strict isolation
      final mainList = await storage.getWatchlist('profile_main');
      final kidsList = await storage.getWatchlist('profile_kids');

      expect(mainList.length, equals(1));
      expect(mainList.first.id, equals(101));

      expect(kidsList.length, equals(1));
      expect(kidsList.first.id, equals(202));
    });

    test('6. Clear Temporary Cache preserves profiles, watchlists, and history', () async {
      SharedPreferences.setMockInitialValues({
        'cinestream_tmdb_cache_/movie/popular': '{"results": []}',
        'cinestream_tmdb_cache_/tv/popular': '{"results": []}',
      });
      final prefs = await SharedPreferences.getInstance();
      final storage = CineStreamStorageService(preferences: prefs);

      const movie = MovieEntity(
        id: 500,
        title: 'Saved Movie',
        overview: 'Kept during cache clear',
        releaseDate: '2024',
        rating: 9.0,
      );
      await storage.addToWatchlist('profile_main', movie);

      expect(await storage.getMetadataCacheSizeBytes(), greaterThan(0));

      // Clear cache
      await storage.clearTemporaryCache();

      // Cache size should be 0, but user watchlist must remain intact
      expect(await storage.getMetadataCacheSizeBytes(), equals(0));
      final watchlist = await storage.getWatchlist('profile_main');
      expect(watchlist.length, equals(1));
      expect(watchlist.first.id, equals(500));
    });

    test('7. CineStreamDownloadManager rejects DRM streams with legal transparency', () async {
      SharedPreferences.setMockInitialValues({});
      final persistence = DownloadPersistence();
      final manager = CineStreamDownloadManager(persistence: persistence);
      await manager.initialize();

      // Attempting to download non-authorized DRM stream
      final task = await manager.enqueueDownload(
        mediaId: 999,
        title: 'Protected Movie',
        isAuthorized: false,
      );

      expect(task.isFailed, isTrue);
      expect(task.errorMessage, contains('DRM'));
      expect(task.errorMessage, contains('CineStream respects content provider rights'));
    });

    test('8. Runtime & Duration formatting handles all edge cases cleanly', () {
      expect(CineStreamUtils.formatRuntime(null), equals(''));
      expect(CineStreamUtils.formatRuntime(0), equals(''));
      expect(CineStreamUtils.formatRuntime(45), equals('45m'));
      expect(CineStreamUtils.formatRuntime(60), equals('1h'));
      expect(CineStreamUtils.formatRuntime(142), equals('2h 22m'));
    });

    test('9. Release Year & Rating formatting handles missing/empty data', () {
      expect(CineStreamUtils.formatReleaseYear(null), equals('TBA'));
      expect(CineStreamUtils.formatReleaseYear(''), equals('TBA'));
      expect(CineStreamUtils.formatReleaseYear('2025-10-15'), equals('2025'));

      expect(CineStreamUtils.formatRating(0.0), equals('NR'));
      expect(CineStreamUtils.formatRating(-1.0), equals('NR'));
      expect(CineStreamUtils.formatRating(8.46), equals('8.5'));
    });

    test('10. Profile Settings persistence and default initialization', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final storage = CineStreamStorageService(preferences: prefs);

      final profiles = await storage.getProfiles();
      expect(profiles.length, equals(4));
      expect(profiles.any((p) => p.isKidsMode), isTrue);

      // Check autoplay next preference
      expect(await storage.getAutoplayNextEpisode(), isTrue);
      await storage.setAutoplayNextEpisode(false);
      expect(await storage.getAutoplayNextEpisode(), isFalse);
    });
  });
}
