import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:soundwave/movies/core/network/cache_manager.dart';
import 'package:soundwave/movies/domain/entities/movie_entity.dart';
import 'package:soundwave/movies/domain/entities/paginated_movies.dart';
import 'package:soundwave/movies/domain/entities/playback_item.dart';
import 'package:soundwave/movies/domain/entities/user_profile.dart';
import 'package:soundwave/movies/domain/repositories/movie_repository.dart';
import 'package:soundwave/movies/routing/cinestream_routes.dart';
import 'package:soundwave/movies/services/downloads/download_manager.dart';
import 'package:soundwave/movies/services/downloads/download_persistence.dart';
import 'package:soundwave/movies/services/downloads/download_task.dart';
import 'package:soundwave/movies/services/downloads/storage_monitor.dart';
import 'package:soundwave/movies/services/notifications/notification_model.dart';
import 'package:soundwave/movies/services/notifications/notification_service.dart';
import 'package:soundwave/movies/services/recommendations/recommendation_engine.dart';
import 'package:soundwave/movies/services/storage_service.dart';

class _FakeRecsRepository implements MovieRepository {
  final List<MovieEntity> sampleAction = [
    const MovieEntity(
      id: 201,
      title: 'Action Movie 1',
      overview: 'Explosions',
      releaseDate: '2023',
      rating: 8.0,
      genreIds: [28],
    ),
    const MovieEntity(
      id: 202,
      title: 'Action Movie 2 (Adult)',
      overview: 'Mature Action',
      releaseDate: '2023',
      rating: 7.5,
      genreIds: [28],
      adult: true,
    ),
  ];

  final List<MovieEntity> sampleTopRated = [
    const MovieEntity(
      id: 301,
      title: 'Classic Drama',
      overview: 'Deep story',
      releaseDate: '1994',
      rating: 9.2,
      genreIds: [18],
    ),
  ];

  @override
  Future<PaginatedMovies> discoverMoviesByGenre(
    int genreId, {
    int page = 1,
    bool forceRefresh = false,
  }) async {
    return PaginatedMovies(
      page: 1,
      totalPages: 1,
      totalResults: sampleAction.length,
      movies: sampleAction,
    );
  }

  @override
  Future<PaginatedMovies> getTopRatedMovies({
    int page = 1,
    bool forceRefresh = false,
  }) async {
    return PaginatedMovies(
      page: 1,
      totalPages: 1,
      totalResults: sampleTopRated.length,
      movies: sampleTopRated,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('CineStream Phase 4 — Production, Offline, Downloads & Recs Tests', () {
    test('1. DownloadTask model serialization and state handling', () {
      final now = DateTime.now();
      final task = DownloadTask(
        id: 'dl_101_0_0',
        mediaId: 101,
        title: 'Interstellar',
        posterPath: '/interstellar.jpg',
        mediaType: 'movie',
        isAuthorizedSource: true,
        status: DownloadStatus.downloading,
        progress: 0.5,
        bytesDownloaded: 500000,
        totalBytes: 1000000,
        createdAt: now,
      );

      final json = task.toJson();
      final fromJson = DownloadTask.fromJson(json);

      expect(fromJson.id, 'dl_101_0_0');
      expect(fromJson.mediaId, 101);
      expect(fromJson.isDownloading, isTrue);
      expect(fromJson.isCompleted, isFalse);
      expect(fromJson.progress, 0.5);
      expect(fromJson.isAuthorizedSource, isTrue);
    });

    test('2. CineStreamDownloadManager rejects unauthorized DRM stream download', () async {
      SharedPreferences.setMockInitialValues({});
      final persistence = DownloadPersistence();
      final manager = CineStreamDownloadManager(persistence: persistence);
      await manager.initialize();

      // Request download without authorized direct video URL (e.g. CineSrc embed stream)
      final task = await manager.enqueueDownload(
        mediaId: 550,
        title: 'Fight Club',
        isAuthorized: false,
      );

      expect(task.status, DownloadStatus.failed);
      expect(task.isAuthorizedSource, isFalse);
      expect(task.errorMessage, contains('CineSrc streaming embeds do not support direct media extraction due to DRM'));

      // Verify task was persisted
      final stored = await persistence.loadTasks();
      expect(stored.length, 1);
      expect(stored.first.id, task.id);
    });

    test('3. CineStreamStorageMonitor correctly formats byte sizes', () {
      expect(CineStreamStorageMonitor.formatBytes(0), '0 B');
      expect(CineStreamStorageMonitor.formatBytes(512), '512 B');
      expect(CineStreamStorageMonitor.formatBytes(1536), '1.5 KB');
      expect(CineStreamStorageMonitor.formatBytes(1048576 * 50), '50.0 MB');
      expect(CineStreamStorageMonitor.formatBytes(1073741824 * 2), '2.00 GB');
    });

    test('4. PersistentTmdbCache handles persistence, TTL, and offline fallback', () async {
      SharedPreferences.setMockInitialValues({});
      final cache = PersistentTmdbCache(defaultTtl: const Duration(seconds: 1));

      const key = '/movie/popular';
      final data = {'results': [{'id': 1, 'title': 'Movie 1'}]};

      await cache.set(key, data);
      expect(await cache.has(key), isTrue);

      // Fresh hit
      final fresh = await cache.get(key);
      expect(fresh, equals(data));

      // Wait for expiration
      await Future<void>.delayed(const Duration(milliseconds: 1100));

      // Expired regular get returns null
      expect(await cache.get(key, allowExpired: false), isNull);

      // Offline fallback: allowExpired returns stale data!
      final offlineData = await cache.get(key, allowExpired: true);
      expect(offlineData, equals(data));

      expect(await cache.getEntryCount(), 1);
      await cache.clear();
      expect(await cache.getEntryCount(), 0);
    });

    test('5. CineNotificationItem JSON serialization and category parsing', () {
      final now = DateTime.now();
      final item = CineNotificationItem(
        id: 42,
        title: 'Watchlist Reminder',
        body: 'Inception is waiting for you!',
        category: NotificationCategory.watchlistReminders,
        timestamp: now,
        payload: '101',
      );

      final json = item.toJson();
      final parsed = CineNotificationItem.fromJson(json);

      expect(parsed.id, 42);
      expect(parsed.title, 'Watchlist Reminder');
      expect(parsed.category, NotificationCategory.watchlistReminders);
      expect(parsed.payload, '101');
    });

    test('6. CineStreamNotificationService records history per profile without Firebase', () async {
      SharedPreferences.setMockInitialValues({});
      final service = CineStreamNotificationService();

      const profileId = 'user_profile_1';
      expect(await service.getHistory(profileId), isEmpty);

      await service.showNotification(
        id: 1,
        title: 'New Movie Available',
        body: 'Dune Part Two is now streaming.',
        category: NotificationCategory.newReleases,
        profileId: profileId,
      );

      final history = await service.getHistory(profileId);
      expect(history.length, 1);
      expect(history.first.title, 'New Movie Available');

      await service.clearHistory(profileId);
      expect(await service.getHistory(profileId), isEmpty);
    });

    test('7. RecommendationEngine computes weighted genre affinities and respects Kids Mode', () async {
      final fakeRepo = _FakeRecsRepository();
      final engine = CineStreamRecommendationEngine(repository: fakeRepo);

      // Profile 1: Adult profile preferring Action (ID 28)
      const adultProfile = UserProfile(
        id: 'p1',
        name: 'Action Fan',
        preferredGenreIds: [28],
        isKidsMode: false,
      );

      final adultRecs = await engine.getPersonalizedRecommendations(
        profile: adultProfile,
        watchlist: const [],
        continueWatching: const [],
        history: const [],
      );

      // Should include both action movies including adult
      expect(adultRecs.any((m) => m.id == 201), isTrue);
      expect(adultRecs.any((m) => m.id == 202), isTrue);

      // Profile 2: Kids Profile preferring Action (ID 28)
      const kidsProfile = UserProfile(
        id: 'p2',
        name: 'Kids Viewer',
        preferredGenreIds: [28],
        isKidsMode: true,
      );

      final kidsRecs = await engine.getPersonalizedRecommendations(
        profile: kidsProfile,
        watchlist: const [],
        continueWatching: const [],
        history: const [],
      );

      // Should filter out movie 202 (adult)
      expect(kidsRecs.any((m) => m.id == 201), isTrue);
      expect(kidsRecs.any((m) => m.id == 202), isFalse);
    });

    test('8. RecommendationEngine excludes completed and currently-watching titles', () async {
      final fakeRepo = _FakeRecsRepository();
      final engine = CineStreamRecommendationEngine(repository: fakeRepo);

      const profile = UserProfile(
        id: 'p1',
        name: 'Viewer',
        preferredGenreIds: [28],
      );

      final watchedItem = PlaybackItem(
        movie: const MovieEntity(
          id: 201,
          title: 'Action Movie 1',
          overview: '',
          releaseDate: '2023',
          rating: 8.0,
          genreIds: [28],
        ),
        progress: 1.0,
        position: const Duration(hours: 2),
        duration: const Duration(hours: 2),
        lastWatched: DateTime(2024, 1, 1),
      );

      final recs = await engine.getPersonalizedRecommendations(
        profile: profile,
        watchlist: const [],
        continueWatching: const [],
        history: [watchedItem],
      );

      // ID 201 was watched, so must be excluded
      expect(recs.any((m) => m.id == 201), isFalse);
    });

    test('9. StorageService persists playback settings and clears cache safely', () async {
      SharedPreferences.setMockInitialValues({
        'cinestream_tmdb_cache_item1': '{"data":"test"}',
        'cinestream_watchlist_p1': '[{"id":101,"title":"Safe","overview":"","releaseDate":"2023","rating":8.0}]',
      });
      final storage = CineStreamStorageService();

      // Default settings
      expect(await storage.getAutoplayNextEpisode(), isTrue);
      expect(await storage.getPreferredOrientation(), 'auto');
      expect(await storage.getSubtitlesEnabled(), isFalse);

      // Update settings
      await storage.setAutoplayNextEpisode(false);
      await storage.setPreferredOrientation('landscape');
      await storage.setSubtitlesEnabled(true);

      expect(await storage.getAutoplayNextEpisode(), isFalse);
      expect(await storage.getPreferredOrientation(), 'landscape');
      expect(await storage.getSubtitlesEnabled(), isTrue);

      // Clear cache safely
      await storage.clearTemporaryCache();

      // Watchlist MUST remain intact!
      final watchlist = await storage.getWatchlist('p1');
      expect(watchlist.length, 1);
      expect(watchlist.first.title, 'Safe');
    });

    test('10. CineStreamRoutes includes settings and all Phase 4 routes', () {
      final routes = CineStreamRoutes.getRoutes();
      final paths = routes.map((r) => (r as dynamic).path).toList();

      expect(paths, contains(CineStreamRoutes.settings));
      expect(paths, contains(CineStreamRoutes.downloads));
      expect(paths, contains(CineStreamRoutes.home));
      expect(paths, contains(CineStreamRoutes.profiles));
    });
  });
}
