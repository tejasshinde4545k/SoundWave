import 'package:soundwave/movies/data/models/movie_model.dart';
import 'package:soundwave/movies/domain/entities/playback_item.dart';

/// Data model for Continue Watching and Playback History persistence.
class PlaybackItemModel extends PlaybackItem {
  const PlaybackItemModel({
    required super.movie,
    required super.progress,
    required super.position,
    required super.duration,
    required super.lastWatched,
  });

  factory PlaybackItemModel.fromEntity(PlaybackItem entity) {
    return PlaybackItemModel(
      movie: entity.movie,
      progress: entity.progress,
      position: entity.position,
      duration: entity.duration,
      lastWatched: entity.lastWatched,
    );
  }

  factory PlaybackItemModel.fromJson(Map<String, dynamic> json) {
    final movieData = json['movie'] is Map ? Map<String, dynamic>.from(json['movie'] as Map) : <String, dynamic>{};
    return PlaybackItemModel(
      movie: MovieModel.fromJson(movieData),
      progress: (json['progress'] as num?)?.toDouble() ?? 0.0,
      position: Duration(seconds: (json['positionSeconds'] as num?)?.toInt() ?? 0),
      duration: Duration(seconds: (json['durationSeconds'] as num?)?.toInt() ?? 0),
      lastWatched: json['lastWatched'] != null
          ? DateTime.tryParse(json['lastWatched'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'movie': MovieModel.fromEntity(movie).toJson(),
      'progress': progress,
      'positionSeconds': position.inSeconds,
      'durationSeconds': duration.inSeconds,
      'lastWatched': lastWatched.toIso8601String(),
    };
  }
}
