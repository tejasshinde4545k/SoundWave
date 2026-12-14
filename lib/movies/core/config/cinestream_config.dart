/// Centralized CineStream configuration.
///
/// API credentials are read securely from compilation environment variables
/// (e.g. `--dart-define=TMDB_API_KEY=...`) to prevent secret leakage in source control.
class CineStreamConfig {
  const CineStreamConfig._();

  /// TMDB API Key loaded securely via environment defines.
  static const String tmdbApiKey = String.fromEnvironment('TMDB_API_KEY');

  /// Base URL for TMDB REST API.
  static const String tmdbBaseUrl = String.fromEnvironment(
    'TMDB_BASE_URL',
    defaultValue: 'https://api.themoviedb.org/3',
  );

  /// Default language query parameter.
  static const String defaultLanguage = 'en-US';

  /// TMDB Image base URLs.
  static const String tmdbImageBaseW500 = 'https://image.tmdb.org/t/p/w500';
  static const String tmdbImageBaseW780 = 'https://image.tmdb.org/t/p/w780';
  static const String tmdbImageBaseOriginal = 'https://image.tmdb.org/t/p/original';

  /// Network timeouts.
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
  static const Duration sendTimeout = Duration(seconds: 15);

  /// Cache TTL for network requests.
  static const Duration defaultCacheTtl = Duration(minutes: 30);

  /// Check whether TMDB credentials have been supplied.
  static bool get isTmdbConfigured => tmdbApiKey.trim().isNotEmpty;
}

