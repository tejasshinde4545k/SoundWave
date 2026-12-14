import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:soundwave/movies/services/downloads/download_persistence.dart';
import 'package:soundwave/movies/services/downloads/download_task.dart';
import 'package:soundwave/movies/services/downloads/storage_monitor.dart';

/// Production download manager enforcing legal compliance and managing authorized downloads.
class CineStreamDownloadManager {
  CineStreamDownloadManager({
    DownloadPersistence? persistence,
    CineStreamStorageMonitor? storageMonitor,
    Dio? dio,
  })  : _persistence = persistence ?? DownloadPersistence(),
        _storageMonitor = storageMonitor ?? const CineStreamStorageMonitor(),
        _dio = dio ?? Dio();

  final DownloadPersistence _persistence;
  final CineStreamStorageMonitor _storageMonitor;
  final Dio _dio;

  final Map<String, CancelToken> _cancelTokens = {};
  final StreamController<List<DownloadTask>> _tasksController =
      StreamController<List<DownloadTask>>.broadcast();

  List<DownloadTask> _tasks = [];

  Stream<List<DownloadTask>> get tasksStream => _tasksController.stream;
  List<DownloadTask> get currentTasks => List.unmodifiable(_tasks);

  /// Initializes by loading persisted tasks.
  Future<void> initialize() async {
    _tasks = await _persistence.loadTasks();
    _tasksController.add(_tasks);
  }

  /// Requests download for a movie or TV show.
  ///
  /// Strictly checks authorization: if the content source does not authorize
  /// video downloading (e.g. CineSrc WebView embeds protected by DRM), the request
  /// is rejected with an explicit legal and technical notice without attempting
  /// stream extraction or DRM bypass.
  Future<DownloadTask> enqueueDownload({
    required int mediaId,
    required String title,
    String? posterPath,
    String? backdropPath,
    String mediaType = 'movie',
    int? seasonNumber,
    int? episodeNumber,
    String? authorizedDownloadUrl,
    bool isAuthorized = false,
  }) async {
    final taskId = 'dl_${mediaId}_${seasonNumber ?? 0}_${episodeNumber ?? 0}';

    // Check if task already exists
    final existingIdx = _tasks.indexWhere((t) => t.id == taskId);
    if (existingIdx != -1) {
      return _tasks[existingIdx];
    }

    if (!isAuthorized || authorizedDownloadUrl == null || authorizedDownloadUrl.isEmpty) {
      // Legally compliant rejection
      final task = DownloadTask(
        id: taskId,
        mediaId: mediaId,
        title: title,
        posterPath: posterPath,
        backdropPath: backdropPath,
        mediaType: mediaType,
        seasonNumber: seasonNumber,
        episodeNumber: episodeNumber,
        status: DownloadStatus.failed,
        errorMessage:
            'Offline download unavailable: CineSrc streaming embeds do not support direct media extraction due to DRM content protection. CineStream respects content provider rights.',
        createdAt: DateTime.now(),
      );

      _tasks = [task, ..._tasks];
      await _persistence.saveTasks(_tasks);
      _tasksController.add(_tasks);
      return task;
    }

    // Authorized download flow
    final task = DownloadTask(
      id: taskId,
      mediaId: mediaId,
      title: title,
      posterPath: posterPath,
      backdropPath: backdropPath,
      mediaType: mediaType,
      seasonNumber: seasonNumber,
      episodeNumber: episodeNumber,
      downloadUrl: authorizedDownloadUrl,
      isAuthorizedSource: true,
      createdAt: DateTime.now(),
    );

    _tasks = [task, ..._tasks];
    await _persistence.saveTasks(_tasks);
    _tasksController.add(_tasks);

    unawaited(_startDownload(task));
    return task;
  }

  Future<void> _startDownload(DownloadTask task) async {
    final dir = await _storageMonitor.getDownloadsDirectory();
    final savePath = '${dir.path}/${task.id}.mp4';

    final cancelToken = CancelToken();
    _cancelTokens[task.id] = cancelToken;

    _updateTask(task.copyWith(status: DownloadStatus.downloading));

    try {
      await _dio.download(
        task.downloadUrl!,
        savePath,
        cancelToken: cancelToken,
        onReceiveProgress: (received, total) {
          if (total > 0) {
            final progress = (received / total).clamp(0.0, 1.0);
            _updateTask(
              task.copyWith(
                status: DownloadStatus.downloading,
                progress: progress,
                bytesDownloaded: received,
                totalBytes: total,
                savedFilePath: savePath,
              ),
            );
          }
        },
      );

      _updateTask(
        task.copyWith(
          status: DownloadStatus.completed,
          progress: 1,
          savedFilePath: savePath,
        ),
      );
    } on DioException catch (dioErr) {
      if (CancelToken.isCancel(dioErr)) {
        _updateTask(task.copyWith(status: DownloadStatus.cancelled));
      } else {
        _updateTask(
          task.copyWith(
            status: DownloadStatus.failed,
            errorMessage: dioErr.message ?? 'Download network failure.',
          ),
        );
      }
    } catch (e) {
      _updateTask(
        task.copyWith(
          status: DownloadStatus.failed,
          errorMessage: e.toString(),
        ),
      );
    } finally {
      _cancelTokens.remove(task.id);
    }
  }

  void _updateTask(DownloadTask updated) {
    _tasks = _tasks.map((t) => t.id == updated.id ? updated : t).toList();
    _persistence.saveTasks(_tasks);
    _tasksController.add(_tasks);
  }

  Future<void> pauseDownload(String taskId) async {
    _cancelTokens[taskId]?.cancel('Paused by user');
    final task = _tasks.firstWhere((t) => t.id == taskId);
    _updateTask(task.copyWith(status: DownloadStatus.paused));
  }

  Future<void> cancelDownload(String taskId) async {
    _cancelTokens[taskId]?.cancel('Cancelled by user');
    final task = _tasks.firstWhere((t) => t.id == taskId);
    _updateTask(task.copyWith(status: DownloadStatus.cancelled));
  }

  Future<void> removeDownload(String taskId) async {
    _cancelTokens[taskId]?.cancel('Removed');
    final task = _tasks.firstWhere((t) => t.id == taskId);

    if (task.savedFilePath != null) {
      try {
        final file = File(task.savedFilePath!);
        if (file.existsSync()) {
          file.deleteSync();
        }
      } catch (e) {
        if (kDebugMode) debugPrint('[Downloads] Failed to delete file: $e');
      }
    }

    _tasks = _tasks.where((t) => t.id != taskId).toList();
    await _persistence.saveTasks(_tasks);
    _tasksController.add(_tasks);
  }

  Future<void> clearAll() async {
    for (final token in _cancelTokens.values) {
      token.cancel('Cleared');
    }
    _cancelTokens.clear();

    for (final task in _tasks) {
      if (task.savedFilePath != null) {
        try {
          final file = File(task.savedFilePath!);
          if (file.existsSync()) file.deleteSync();
        } catch (_) {}
      }
    }

    _tasks = [];
    await _persistence.clearTasks();
    _tasksController.add(_tasks);
  }

  void dispose() {
    _tasksController.close();
  }
}
