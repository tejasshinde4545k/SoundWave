/// Domain entity representing a YouTube or Vimeo trailer / teaser video for a title.
class MediaVideo {
  const MediaVideo({
    required this.id,
    required this.key,
    required this.name,
    required this.site,
    required this.type,
    this.official = true,
  });

  final String id;
  final String key;
  final String name;
  final String site;
  final String type;
  final bool official;

  bool get isYouTube => site.toLowerCase() == 'youtube';
  String get youtubeUrl => 'https://www.youtube.com/watch?v=$key';
  String? get youTubeWatchUrl => isYouTube ? youtubeUrl : null;
  String get youtubeThumbnailUrl => 'https://img.youtube.com/vi/$key/hqdefault.jpg';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MediaVideo && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
