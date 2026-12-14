import 'package:soundwave/movies/domain/entities/movie_entity.dart';

/// Represents a movie playback session for Continue Watching and History.
class PlaybackItem {
  const PlaybackItem({
    required this.movie,
    required this.progress,
    required this.position,
    required this.duration,
    required this.lastWatched,
  });

  final MovieEntity movie;
  final double progress; // 0.0 to 1.0
  final Duration position;
  final Duration duration;
  final DateTime lastWatched;

  PlaybackItem copyWith({
    MovieEntity? movie,
    double? progress,
    Duration? position,
    Duration? duration,
    DateTime? lastWatched,
  }) {
    return PlaybackItem(
      movie: movie ?? this.movie,
      progress: progress ?? this.progress,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      lastWatched: lastWatched ?? this.lastWatched,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlaybackItem &&
          runtimeType == other.runtimeType &&
          movie.id == other.movie.id;

  @override
  int get hashCode => movie.id.hashCode;
}

