import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:soundwave/movies/core/config/cinestream_config.dart';
import 'package:soundwave/movies/core/theme/cinestream_theme.dart';
import 'package:soundwave/movies/routing/cinestream_routes.dart';

export 'core/config/cinestream_config.dart';
export 'core/constants/cinestream_constants.dart';
export 'core/errors/cinestream_exceptions.dart';
export 'core/network/api_client.dart';
export 'core/network/cache_manager.dart';
export 'core/network/connectivity_service.dart';
export 'core/theme/cinestream_theme.dart';
export 'core/utils/cinestream_utils.dart';
export 'data/datasources/tmdb_remote_data_source.dart';
export 'data/models/genre_model.dart';
export 'data/models/media_credit_model.dart';
export 'data/models/media_details_model.dart';
export 'data/models/media_video_model.dart';
export 'data/models/movie_model.dart';
export 'data/models/paginated_movies_model.dart';
export 'data/models/playback_item_model.dart';
export 'data/models/tv_episode_model.dart';
export 'data/models/tv_season_model.dart';
export 'data/models/user_profile_model.dart';
export 'data/repositories/movie_repository_impl.dart';
export 'domain/entities/genre_entity.dart';
export 'domain/entities/media_credit.dart';
export 'domain/entities/media_details_entity.dart';
export 'domain/entities/media_video.dart';
export 'domain/entities/movie_entity.dart';
export 'domain/entities/paginated_movies.dart';
export 'domain/entities/playback_item.dart';
export 'domain/entities/tv_episode_entity.dart';
export 'domain/entities/tv_season_entity.dart';
export 'domain/entities/tv_show_entity.dart';
export 'domain/entities/user_profile.dart';
export 'domain/repositories/movie_repository.dart';
export 'domain/usecases/get_popular_movies.dart';
export 'domain/usecases/get_trending_movies.dart';
export 'domain/usecases/search_movies.dart';
export 'models/movie.dart';
export 'presentation/providers/cinestream_providers.dart';
export 'presentation/screens/cinestream_details_page.dart';
export 'presentation/screens/cinestream_downloads_page.dart';
export 'presentation/screens/cinestream_explore_screen.dart';
export 'presentation/screens/cinestream_genre_discovery_screen.dart';
export 'presentation/screens/cinestream_home_page.dart';
export 'presentation/screens/cinestream_player_page.dart';
export 'presentation/screens/cinestream_profiles_page.dart';
export 'presentation/screens/cinestream_search_screen.dart';
export 'presentation/screens/cinestream_settings_page.dart';
export 'presentation/widgets/movie_card.dart';
export 'presentation/widgets/movie_featured_banner.dart';
export 'presentation/widgets/movie_shelf.dart';
export 'routing/cinestream_routes.dart';
export 'services/cinesrc_service.dart';
export 'services/downloads/download_manager.dart';
export 'services/downloads/download_persistence.dart';
export 'services/downloads/download_providers.dart';
export 'services/downloads/download_task.dart';
export 'services/downloads/storage_monitor.dart';
export 'services/firebase_service.dart';
export 'services/notifications/notification_model.dart';
export 'services/notifications/notification_providers.dart';
export 'services/notifications/notification_service.dart';
export 'services/recommendations/recommendation_engine.dart';
export 'services/storage_service.dart';
export 'services/tmdb_service.dart';

/// Central entry point for the CineStream module.
///
/// Encapsulates routing, theming, configuration, and module lifecycle.
class CineStreamModule {
  const CineStreamModule._();

  /// CineStream centralized Material 3 dark theme.
  static ThemeData get theme => CineStreamTheme.darkTheme;

  /// CineStream isolated route definitions for GoRouter.
  static List<RouteBase> get routes => CineStreamRoutes.getRoutes();

  /// Initializes CineStream module prerequisites.
  static Future<void> initialize() async {
    if (!CineStreamConfig.isTmdbConfigured) {
      debugPrint(
        '[CineStream] Warning: TMDB_API_KEY environment variable is not defined. '
        'Run Flutter with --dart-define=TMDB_API_KEY=your_key.',
      );
    }
  }
}
