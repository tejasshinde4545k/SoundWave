import 'package:soundwave/movies/domain/entities/media_video.dart';

/// Data model for Movie and TV video trailers.
class MediaVideoModel extends MediaVideo {
  const MediaVideoModel({
    required super.id,
    required super.key,
    required super.name,
    required super.site,
    required super.type,
    super.official = true,
  });

  factory MediaVideoModel.fromJson(Map<String, dynamic> json) {
    return MediaVideoModel(
      id: (json['id'] ?? '').toString(),
      key: (json['key'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      site: (json['site'] ?? '').toString(),
      type: (json['type'] ?? '').toString(),
      official: json['official'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'key': key,
      'name': name,
      'site': site,
      'type': type,
      'official': official,
    };
  }
}

