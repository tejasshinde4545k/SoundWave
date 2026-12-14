
/// Helper utilities for CineStream.
class CineStreamUtils {
  const CineStreamUtils._();

  /// Formats release date into a 4-digit release year string, or 'TBA'.
  static String formatReleaseYear(String? releaseDate) {
    if (releaseDate == null || releaseDate.trim().isEmpty) {
      return 'TBA';
    }
    final trimmed = releaseDate.trim();
    if (trimmed.length >= 4) {
      return trimmed.substring(0, 4);
    }
    return trimmed;
  }

  /// Formats movie rating to 1 decimal place.
  static String formatRating(double rating) {
    if (rating <= 0.0) return 'NR';
    return rating.toStringAsFixed(1);
  }

  /// Resolves full TMDB poster URL with fallback.
  static String? resolvePosterUrl(String? posterPath, {String size = 'w500'}) {
    if (posterPath == null || posterPath.trim().isEmpty) return null;
    final path = posterPath.startsWith('/') ? posterPath : '/$posterPath';
    return 'https://image.tmdb.org/t/p/$size$path';
  }

  /// Resolves full TMDB backdrop URL.
  static String? resolveBackdropUrl(String? backdropPath, {String size = 'w780'}) {
    if (backdropPath == null || backdropPath.trim().isEmpty) return null;
    final path = backdropPath.startsWith('/') ? backdropPath : '/$backdropPath';
    return 'https://image.tmdb.org/t/p/$size$path';
  }

  /// Formats duration in minutes to hours and minutes (e.g. 142 -> 2h 22m).
  static String formatDuration(int? runtimeMinutes) {
    if (runtimeMinutes == null || runtimeMinutes <= 0) return '';
    final hours = runtimeMinutes ~/ 60;
    final minutes = runtimeMinutes % 60;
    if (hours > 0 && minutes > 0) {
      return '${hours}h ${minutes}m';
    } else if (hours > 0) {
      return '${hours}h';
    }
    return '${minutes}m';
  }

  /// Alias for [formatDuration].
  static String formatRuntime(int? runtimeMinutes) => formatDuration(runtimeMinutes);

  /// Determines whether content is suitable for Kids Mode.
  ///
  /// Evaluates adult flag, mature genres (Horror, Crime, War), and certification ratings.
  static bool isSuitableForKids({
    bool adult = false,
    List<int> genreIds = const [],
    String? certification,
  }) {
    if (adult) return false;

    // TMDB mature genre IDs:
    // 27 = Horror, 80 = Crime, 10752 = War, 10768 = War & Politics (TV)
    const matureGenreIds = {27, 80, 10752, 10768};
    for (final id in genreIds) {
      if (matureGenreIds.contains(id)) return false;
    }

    if (certification != null && certification.trim().isNotEmpty) {
      final cert = certification.toUpperCase().trim();
      if (cert == 'R' ||
          cert == 'NC-17' ||
          cert == 'TV-MA' ||
          cert == '18' ||
          cert == '18+' ||
          cert == 'MA') {
        return false;
      }
    }

    return true;
  }

  /// Sanitizes a URI for logging by redacting sensitive query parameters like `api_key`.
  static String sanitizeUri(Uri uri) {
    return uri.toString().replaceAll(RegExp('api_key=[^&]+'), 'api_key=***');
  }
}
