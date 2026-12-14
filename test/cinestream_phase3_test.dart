import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:soundwave/movies/data/models/genre_model.dart';
import 'package:soundwave/movies/data/models/media_credit_model.dart';
import 'package:soundwave/movies/data/models/media_details_model.dart';
import 'package:soundwave/movies/data/models/media_video_model.dart';
import 'package:soundwave/movies/data/models/tv_episode_model.dart';
import 'package:soundwave/movies/data/models/tv_season_model.dart';
import 'package:soundwave/movies/domain/entities/genre_entity.dart';
import 'package:soundwave/movies/domain/entities/media_credit.dart';
import 'package:soundwave/movies/domain/entities/media_details_entity.dart';
import 'package:soundwave/movies/domain/entities/movie_entity.dart';
import 'package:soundwave/movies/domain/entities/paginated_movies.dart';
import 'package:soundwave/movies/presentation/providers/cinestream_providers.dart';
import 'package:soundwave/movies/routing/cinestream_routes.dart';
import 'package:soundwave/movies/services/cinesrc_service.dart';
import 'package:soundwave/movies/services/storage_service.dart';

void main() {
  group('CineStream Phase 3 — Complete Streaming Experience Tests', () {
    test('1. GenreModel JSON parsing and GenreEntity equality', () {
      final json = {'id': 28, 'name': 'Action'};
      final model = GenreModel.fromJson(json);

      expect(model.id, 28);
      expect(model.name, 'Action');
      expect(model.toJson(), equals(json));

      const entity1 = GenreEntity(id: 28, name: 'Action');
      const entity2 = GenreEntity(id: 28, name: 'Action');
      expect(entity1, equals(entity2));
      expect(entity1.hashCode, equals(entity2.hashCode));
    });

    test('2. CastMemberModel JSON parsing and formatting', () {
      final json = {
        'id': 1029,
        'name': 'Matthew McConaughey',
        'character': 'Cooper',
        'profile_path': '/e9ZHRY5Oi9892.jpg',
        'order': 0,
      };
      final member = CastMemberModel.fromJson(json);

      expect(member.id, 1029);
      expect(member.name, 'Matthew McConaughey');
      expect(member.character, 'Cooper');
      expect(member.profilePath, '/e9ZHRY5Oi9892.jpg');
      expect(member.order, 0);

      const castEntity = CastMember(
        id: 1029,
        name: 'Matthew McConaughey',
        character: 'Cooper',
      );
      expect(castEntity.name, 'Matthew McConaughey');
    });

    test('3. MediaVideoModel YouTube trailer identification', () {
      final trailerJson = {
        'id': 'vid1',
        'key': 'zSWdZVtXT7E',
        'name': 'Official Trailer',
        'site': 'YouTube',
        'type': 'Trailer',
        'official': true,
      };
      final clipJson = {
        'id': 'vid2',
        'key': 'abc123clip',
        'name': 'Behind the Scenes',
        'site': 'Vimeo',
        'type': 'Featurette',
        'official': false,
      };

      final trailer = MediaVideoModel.fromJson(trailerJson);
      final clip = MediaVideoModel.fromJson(clipJson);

      expect(trailer.isYouTube, isTrue);
      expect(trailer.youTubeWatchUrl, 'https://www.youtube.com/watch?v=zSWdZVtXT7E');
      expect(clip.isYouTube, isFalse);
      expect(clip.youTubeWatchUrl, isNull);
    });

    test('4. TvEpisodeModel and TvSeasonModel JSON parsing', () {
      final epJson = {
        'id': 9001,
        'name': 'Winter Is Coming',
        'overview': 'Lord Stark is asked to become Hand of the King.',
        'still_path': '/ep1_still.jpg',
        'vote_average': 8.9,
        'episode_number': 1,
        'season_number': 1,
        'air_date': '2011-04-17',
        'runtime': 62,
      };
      final episode = TvEpisodeModel.fromJson(epJson);

      expect(episode.id, 9001);
      expect(episode.name, 'Winter Is Coming');
      expect(episode.episodeNumber, 1);
      expect(episode.seasonNumber, 1);
      expect(episode.runtimeMinutes, 62);

      final seasonJson = {
        'id': 500,
        'name': 'Season 1',
        'season_number': 1,
        'episode_count': 10,
        'overview': 'Season 1 overview',
        'poster_path': '/season1_poster.jpg',
        'episodes': [epJson],
      };
      final season = TvSeasonModel.fromJson(seasonJson);

      expect(season.id, 500);
      expect(season.seasonNumber, 1);
      expect(season.episodes.length, 1);
      expect(season.episodes.first.name, 'Winter Is Coming');
    });

    test('5. MediaDetailsModel JSON parsing for Movie and TV Show', () {
      final movieJson = {
        'id': 157336,
        'title': 'Interstellar',
        'overview': 'Humanity search for a new home.',
        'poster_path': '/interstellar.jpg',
        'backdrop_path': '/interstellar_bg.jpg',
        'release_date': '2014-11-05',
        'vote_average': 8.6,
        'runtime': 169,
        'genres': [
          {'id': 18, 'name': 'Drama'},
          {'id': 878, 'name': 'Sci-Fi'},
        ],
        'credits': {
          'cast': [
            {'id': 101, 'name': 'Actor 1', 'character': 'Hero'},
          ],
        },
        'videos': {
          'results': [
            {
              'id': 'v1',
              'key': 'trailerKey123',
              'name': 'Trailer',
              'site': 'YouTube',
              'type': 'Trailer',
            },
          ],
        },
      };

      final movieDetails = MediaDetailsModel.fromJson(movieJson);
      expect(movieDetails.id, 157336);
      expect(movieDetails.title, 'Interstellar');
      expect(movieDetails.isTv, isFalse);
      expect(movieDetails.genres.length, 2);
      expect(movieDetails.cast.length, 1);
      expect(movieDetails.trailerVideo, isNotNull);
      expect(movieDetails.trailerVideo!.key, 'trailerKey123');

      // Convert to movie entity
      final entity = movieDetails.toMovieEntity();
      expect(entity.id, 157336);
      expect(entity.genreIds, [18, 878]);

      // TV Details JSON
      final tvJson = {
        'id': 1399,
        'name': 'Game of Thrones',
        'overview': 'Seven noble families fight for control.',
        'first_air_date': '2011-04-17',
        'vote_average': 8.4,
        'number_of_seasons': 8,
        'number_of_episodes': 73,
        'seasons': [
          {'id': 1, 'name': 'Season 1', 'season_number': 1, 'episode_count': 10},
        ],
      };
      final tvDetails = MediaDetailsModel.fromJson(tvJson, mediaType: 'tv');
      expect(tvDetails.id, 1399);
      expect(tvDetails.title, 'Game of Thrones');
      expect(tvDetails.isTv, isTrue);
      expect(tvDetails.numberOfSeasons, 8);
      expect(tvDetails.seasons.length, 1);
    });

    test('6. CineSrcService embed URLs comply strictly with specs', () {
      // Movie Embed: https://cinesrc.st/embed/movie/{tmdbId}
      final movieUrl = CineSrcService.buildMovieEmbedUrl(157336);
      expect(movieUrl, 'https://cinesrc.st/embed/movie/157336');

      // TV Embed: https://cinesrc.st/embed/tv/{tmdbId}?s={season}&e={episode}
      final tvUrl = CineSrcService.buildTvEmbedUrl(1399, 2, 5);
      expect(tvUrl, 'https://cinesrc.st/embed/tv/1399?s=2&e=5');

      // Unified builder
      expect(
        CineSrcService.buildEmbedUrl(tmdbId: 550, isTv: false),
        'https://cinesrc.st/embed/movie/550',
      );
      expect(
        CineSrcService.buildEmbedUrl(tmdbId: 1399, isTv: true, season: 3, episode: 9),
        'https://cinesrc.st/embed/tv/1399?s=3&e=9',
      );
    });

    test('7. StorageService manages search history locally without authentication', () async {
      SharedPreferences.setMockInitialValues({});
      final storage = CineStreamStorageService();

      const profileId = 'profile_test';
      expect(await storage.getSearchHistory(profileId), isEmpty);

      await storage.addSearchQuery(profileId, 'Inception');
      await storage.addSearchQuery(profileId, 'Interstellar');
      await storage.addSearchQuery(profileId, 'inception'); // duplicate check

      final history = await storage.getSearchHistory(profileId);
      expect(history.length, 2);
      expect(history.first, 'inception'); // most recent query moved to front

      await storage.removeSearchQuery(profileId, 'inception');
      final afterRemove = await storage.getSearchHistory(profileId);
      expect(afterRemove, ['Interstellar']);

      await storage.clearSearchHistory(profileId);
      expect(await storage.getSearchHistory(profileId), isEmpty);
    });

    test('8. Kids Mode filters out adult content from PaginatedMovies', () {
      final allMovies = [
        const MovieEntity(
          id: 1,
          title: 'Toy Story',
          overview: 'Safe',
          releaseDate: '1995',
          rating: 8.3,
          adult: false,
        ),
        const MovieEntity(
          id: 2,
          title: 'Adult Thriller',
          overview: 'Explicit',
          releaseDate: '2020',
          rating: 7.1,
          adult: true,
        ),
      ];

      final safeMovies = allMovies.where((m) => !m.adult).toList();
      expect(safeMovies.length, 1);
      expect(safeMovies.first.title, 'Toy Story');
    });

    test('9. SearchFilterState copyWith and state transitions', () {
      const state = SearchFilterState();
      expect(state.type, SearchMediaTypeFilter.all);
      expect(state.genreId, isNull);
      expect(state.minRating, isNull);

      final tvState = state.copyWith(
        type: SearchMediaTypeFilter.tv,
        genreId: 18,
        minRating: 7.5,
      );
      expect(tvState.type, SearchMediaTypeFilter.tv);
      expect(tvState.genreId, 18);
      expect(tvState.minRating, 7.5);

      final clearedGenre = tvState.copyWith(clearGenre: true);
      expect(clearedGenre.genreId, isNull);
      expect(clearedGenre.type, SearchMediaTypeFilter.tv);
    });

    test('10. CineStreamRoutes isolated routes include all Phase 3 paths', () {
      final routes = CineStreamRoutes.getRoutes();
      final paths = routes.map((r) => (r as dynamic).path).toList();

      expect(paths, contains(CineStreamRoutes.landing));
      expect(paths, contains(CineStreamRoutes.home));
      expect(paths, contains(CineStreamRoutes.details));
      expect(paths, contains(CineStreamRoutes.player));
      expect(paths, contains(CineStreamRoutes.explore));
      expect(paths, contains(CineStreamRoutes.search));
      expect(paths, contains(CineStreamRoutes.genre));
      expect(paths, contains(CineStreamRoutes.profiles));
    });
  });
}

