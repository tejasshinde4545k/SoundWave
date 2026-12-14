import 'dart:io';
import 'package:path_provider/path_provider.dart';

/// Monitoring utility for download storage and disk usage.
class CineStreamStorageMonitor {
  const CineStreamStorageMonitor();

  /// Gets the dedicated local downloads directory.
  Future<Directory> getDownloadsDirectory() async {
    final appDocDir = await getApplicationDocumentsDirectory();
    final downloadDir = Directory('${appDocDir.path}/cinestream_downloads');
    if (!downloadDir.existsSync()) {
      downloadDir.createSync(recursive: true);
    }
    return downloadDir;
  }

  /// Calculates the total size of downloaded media files in bytes.
  Future<int> getDownloadsSizeBytes() async {
    try {
      final dir = await getDownloadsDirectory();
      var total = 0;
      if (dir.existsSync()) {
        final files = dir.listSync(recursive: true, followLinks: false);
        for (final entity in files) {
          if (entity is File) {
            total += entity.lengthSync();
          }
        }
      }
      return total;
    } catch (_) {
      return 0;
    }
  }

  /// Formats byte count to a readable human string (e.g. 142.5 MB, 1.2 GB).
  static String formatBytes(int bytes) {
    if (bytes <= 0) return '0 B';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }
}

