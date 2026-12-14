/// Status of an authorized download task.
enum DownloadStatus {
  waiting,
  downloading,
  paused,
  completed,
  failed,
  cancelled,
}

/// Model representing a download item with legal compliance and status tracking.
class DownloadTask {
  const DownloadTask({
    required this.id,
    required this.mediaId,
    required this.title,
    this.posterPath,
    this.backdropPath,
    this.mediaType = 'movie',
    this.seasonNumber,
    this.episodeNumber,
    this.downloadUrl,
    this.savedFilePath,
    this.status = DownloadStatus.waiting,
    this.progress = 0.0,
    this.bytesDownloaded = 0,
    this.totalBytes = 0,
    this.errorMessage,
    this.isAuthorizedSource = false,
    required this.createdAt,
  });

  factory DownloadTask.fromJson(Map<String, dynamic> json) {
    return DownloadTask(
      id: json['id'] as String,
      mediaId: (json['mediaId'] as num).toInt(),
      title: json['title'] as String,
      posterPath: json['posterPath'] as String?,
      backdropPath: json['backdropPath'] as String?,
      mediaType: json['mediaType'] as String? ?? 'movie',
      seasonNumber: (json['seasonNumber'] as num?)?.toInt(),
      episodeNumber: (json['episodeNumber'] as num?)?.toInt(),
      downloadUrl: json['downloadUrl'] as String?,
      savedFilePath: json['savedFilePath'] as String?,
      status: DownloadStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => DownloadStatus.failed,
      ),
      progress: (json['progress'] as num?)?.toDouble() ?? 0.0,
      bytesDownloaded: (json['bytesDownloaded'] as num?)?.toInt() ?? 0,
      totalBytes: (json['totalBytes'] as num?)?.toInt() ?? 0,
      errorMessage: json['errorMessage'] as String?,
      isAuthorizedSource: json['isAuthorizedSource'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  final String id;
  final int mediaId;
  final String title;
  final String? posterPath;
  final String? backdropPath;
  final String mediaType;
  final int? seasonNumber;
  final int? episodeNumber;
  final String? downloadUrl;
  final String? savedFilePath;
  final DownloadStatus status;
  final double progress;
  final int bytesDownloaded;
  final int totalBytes;
  final String? errorMessage;
  final bool isAuthorizedSource;
  final DateTime createdAt;

  bool get isCompleted => status == DownloadStatus.completed;
  bool get isFailed => status == DownloadStatus.failed;
  bool get isDownloading => status == DownloadStatus.downloading;

  DownloadTask copyWith({
    String? id,
    int? mediaId,
    String? title,
    String? posterPath,
    String? backdropPath,
    String? mediaType,
    int? seasonNumber,
    int? episodeNumber,
    String? downloadUrl,
    String? savedFilePath,
    DownloadStatus? status,
    double? progress,
    int? bytesDownloaded,
    int? totalBytes,
    String? errorMessage,
    bool? isAuthorizedSource,
    DateTime? createdAt,
  }) {
    return DownloadTask(
      id: id ?? this.id,
      mediaId: mediaId ?? this.mediaId,
      title: title ?? this.title,
      posterPath: posterPath ?? this.posterPath,
      backdropPath: backdropPath ?? this.backdropPath,
      mediaType: mediaType ?? this.mediaType,
      seasonNumber: seasonNumber ?? this.seasonNumber,
      episodeNumber: episodeNumber ?? this.episodeNumber,
      downloadUrl: downloadUrl ?? this.downloadUrl,
      savedFilePath: savedFilePath ?? this.savedFilePath,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      bytesDownloaded: bytesDownloaded ?? this.bytesDownloaded,
      totalBytes: totalBytes ?? this.totalBytes,
      errorMessage: errorMessage ?? this.errorMessage,
      isAuthorizedSource: isAuthorizedSource ?? this.isAuthorizedSource,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'mediaId': mediaId,
        'title': title,
        'posterPath': posterPath,
        'backdropPath': backdropPath,
        'mediaType': mediaType,
        'seasonNumber': seasonNumber,
        'episodeNumber': episodeNumber,
        'downloadUrl': downloadUrl,
        'savedFilePath': savedFilePath,
        'status': status.name,
        'progress': progress,
        'bytesDownloaded': bytesDownloaded,
        'totalBytes': totalBytes,
        'errorMessage': errorMessage,
        'isAuthorizedSource': isAuthorizedSource,
        'createdAt': createdAt.toIso8601String(),
      };
}

