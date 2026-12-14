import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:soundwave/movies/domain/entities/movie_entity.dart';
import 'package:soundwave/movies/presentation/screens/cinestream_details_page.dart';
import 'package:soundwave/movies/presentation/screens/cinestream_downloads_page.dart';
import 'package:soundwave/movies/presentation/screens/cinestream_episodes_page.dart';
import 'package:soundwave/movies/presentation/screens/cinestream_explore_screen.dart';
import 'package:soundwave/movies/presentation/screens/cinestream_genre_discovery_screen.dart';
import 'package:soundwave/movies/presentation/screens/cinestream_home_page.dart';
import 'package:soundwave/movies/presentation/screens/cinestream_onboarding_page.dart';
import 'package:soundwave/movies/presentation/screens/cinestream_player_page.dart';
import 'package:soundwave/movies/presentation/screens/cinestream_profiles_page.dart';
import 'package:soundwave/movies/presentation/screens/cinestream_search_screen.dart';
import 'package:soundwave/movies/presentation/screens/cinestream_settings_page.dart';
import 'package:soundwave/movies/presentation/screens/cinestream_sign_in_page.dart';

/// Central route definitions and paths for CineStream.
///
/// CineStream is an open-access application: Authentication is completely removed.
class CineStreamRoutes {
  const CineStreamRoutes._();

  static const String landing = '/movies';
  static const String signIn = '/movies/sign-in';
  static const String profiles = '/movies/profiles';
  static const String home = '/movies/home';
  static const String details = '/movies/details';
  static const String player = '/movies/player';
  static const String episodes = '/movies/episodes';
  static const String downloads = '/movies/downloads';
  static const String explore = '/movies/explore';
  static const String search = '/movies/search';
  static const String genre = '/movies/genre';
  static const String settings = '/movies/settings';

  /// Returns the isolated CineStream route definitions for GoRouter.
  static List<RouteBase> getRoutes({
    Page<dynamic> Function(BuildContext context, GoRouterState state, Widget child)?
        pageBuilder,
  }) {
    Page<dynamic> defaultPageBuilder(
      BuildContext context,
      GoRouterState state,
      Widget child,
    ) {
      if (pageBuilder != null) {
        return pageBuilder(context, state, child);
      }
      return MaterialPage<dynamic>(
        key: state.pageKey,
        restorationId: state.pageKey.value,
        child: child,
      );
    }

    return [
      GoRoute(
        path: landing,
        pageBuilder: (context, state) =>
            defaultPageBuilder(context, state, const CineStreamOnboardingPage()),
      ),
      // Obsolete sign-in path redirects directly to open-access home
      GoRoute(
        path: signIn,
        redirect: (context, state) => home,
        pageBuilder: (context, state) =>
            defaultPageBuilder(context, state, const CineStreamSignInPage()),
      ),
      GoRoute(
        path: profiles,
        pageBuilder: (context, state) =>
            defaultPageBuilder(context, state, const CineStreamProfilesPage()),
      ),
      GoRoute(
        path: home,
        pageBuilder: (context, state) =>
            defaultPageBuilder(context, state, const CineStreamHomePage()),
      ),
      GoRoute(
        path: details,
        pageBuilder: (context, state) {
          final movie =
              state.extra is MovieEntity ? state.extra as MovieEntity : null;
          return defaultPageBuilder(
            context,
            state,
            CineStreamDetailsPage(
              movie: movie,
              movieId: movie?.id,
              mediaType: movie?.mediaType ?? 'movie',
            ),
          );
        },
      ),
      GoRoute(
        path: player,
        pageBuilder: (context, state) {
          final movie =
              state.extra is MovieEntity ? state.extra as MovieEntity : null;
          return defaultPageBuilder(
            context,
            state,
            CineStreamPlayerPage(
              movie: movie,
              tmdbId: movie?.id,
              title: movie?.title ?? 'Interstellar',
              isTv: movie?.isTv ?? false,
            ),
          );
        },
      ),
      GoRoute(
        path: episodes,
        pageBuilder: (context, state) =>
            defaultPageBuilder(context, state, const CineStreamEpisodesPage()),
      ),
      GoRoute(
        path: downloads,
        pageBuilder: (context, state) =>
            defaultPageBuilder(context, state, const CineStreamDownloadsPage()),
      ),
      GoRoute(
        path: settings,
        pageBuilder: (context, state) =>
            defaultPageBuilder(context, state, const CineStreamSettingsPage()),
      ),
      GoRoute(
        path: explore,
        pageBuilder: (context, state) =>
            defaultPageBuilder(context, state, const CineStreamExploreScreen()),
      ),
      GoRoute(
        path: search,
        pageBuilder: (context, state) =>
            defaultPageBuilder(context, state, const CineStreamSearchScreen()),
      ),
      GoRoute(
        path: genre,
        pageBuilder: (context, state) {
          final extraMap =
              state.extra is Map<String, dynamic> ? state.extra as Map<String, dynamic> : null;
          final genreId = extraMap?['genreId'] as int? ?? 28;
          final genreName = extraMap?['genreName'] as String? ?? 'Action';
          final isTv = extraMap?['isTv'] as bool? ?? false;
          return defaultPageBuilder(
            context,
            state,
            CineStreamGenreDiscoveryScreen(
              genreId: genreId,
              genreName: genreName,
              isTv: isTv,
            ),
          );
        },
      ),
    ];
  }
}
