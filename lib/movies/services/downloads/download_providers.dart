import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soundwave/movies/services/downloads/download_manager.dart';
import 'package:soundwave/movies/services/downloads/download_task.dart';
import 'package:soundwave/movies/services/downloads/storage_monitor.dart';

final storageMonitorProvider = Provider<CineStreamStorageMonitor>((ref) {
  return const CineStreamStorageMonitor();
});

final downloadManagerProvider = Provider<CineStreamDownloadManager>((ref) {
  final monitor = ref.watch(storageMonitorProvider);
  final manager = CineStreamDownloadManager(storageMonitor: monitor)..initialize();
  ref.onDispose(manager.dispose);
  return manager;
});

class DownloadsListNotifier extends Notifier<List<DownloadTask>> {
  @override
  List<DownloadTask> build() {
    final manager = ref.watch(downloadManagerProvider);
    final sub = manager.tasksStream.listen((tasks) {
      state = tasks;
    });
    ref.onDispose(sub.cancel);
    return manager.currentTasks;
  }

  Future<void> removeTask(String taskId) async {
    final manager = ref.read(downloadManagerProvider);
    await manager.removeDownload(taskId);
  }

  Future<void> clearAll() async {
    final manager = ref.read(downloadManagerProvider);
    await manager.clearAll();
  }
}

final downloadsListProvider =
    NotifierProvider<DownloadsListNotifier, List<DownloadTask>>(
  DownloadsListNotifier.new,
);

final downloadedBytesProvider = FutureProvider.autoDispose<int>((ref) async {
  final monitor = ref.watch(storageMonitorProvider);
  return monitor.getDownloadsSizeBytes();
});
