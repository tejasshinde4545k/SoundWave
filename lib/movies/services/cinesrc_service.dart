/// Service providing embed playback URLs for CineSrc streaming integration.
class CineSrcService {
  const CineSrcService();

  static const String baseEmbedUrl = 'https://cinesrc.st/embed';

  /// Builds the CineSrc movie embed URL: `https://cinesrc.st/embed/movie/{tmdbId}`
  static String buildMovieEmbedUrl(int tmdbId) {
    return '$baseEmbedUrl/movie/$tmdbId';
  }

  /// Builds the CineSrc TV episode embed URL: `https://cinesrc.st/embed/tv/{tmdbId}?s={season}&e={episode}`
  static String buildTvEmbedUrl(int tmdbId, int season, int episode) {
    final s = season > 0 ? season : 1;
    final e = episode > 0 ? episode : 1;
    return '$baseEmbedUrl/tv/$tmdbId?s=$s&e=$e';
  }

  /// Unified embed URL generator.
  static String buildEmbedUrl({
    required int tmdbId,
    bool isTv = false,
    int season = 1,
    int episode = 1,
  }) {
    if (isTv) {
      return buildTvEmbedUrl(tmdbId, season, episode);
    }
    return buildMovieEmbedUrl(tmdbId);
  }

  Future<String?> resolvePlaybackStreamUrl({
    required int tmdbId,
    int? season,
    int? episode,
  }) async {
    if (season != null && episode != null) {
      return buildTvEmbedUrl(tmdbId, season, episode);
    }
    return buildMovieEmbedUrl(tmdbId);
  }

  bool isAvailableInRegion() => true;
}

/// Placeholder for backward compatibility.
class CineSrcServicePlaceholder extends CineSrcService {
  const CineSrcServicePlaceholder();

  @override
  bool isAvailableInRegion() => false;
}
