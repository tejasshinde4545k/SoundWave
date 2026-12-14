import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:soundwave/movies/core/constants/cinestream_constants.dart';
import 'package:soundwave/movies/core/theme/cinestream_theme.dart';
import 'package:soundwave/movies/core/utils/cinestream_utils.dart';
import 'package:soundwave/movies/routing/cinestream_routes.dart';
import 'package:soundwave/movies/services/downloads/download_providers.dart';
import 'package:soundwave/movies/services/downloads/download_task.dart';
import 'package:soundwave/movies/services/downloads/storage_monitor.dart';
import 'package:soundwave/movies/widgets/movie_poster_image.dart';

/// CineStream Offline Downloads Page with storage monitoring, task management,
/// and legal DRM content protection disclosure.
class CineStreamDownloadsPage extends ConsumerStatefulWidget {
  const CineStreamDownloadsPage({super.key});

  @override
  ConsumerState<CineStreamDownloadsPage> createState() =>
      _CineStreamDownloadsPageState();
}

class _CineStreamDownloadsPageState extends ConsumerState<CineStreamDownloadsPage> {
  String _selectedFilter = 'all';

  void _confirmClearAll(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: CineStreamTheme.card,
        title: const Text('Clear All Downloads?'),
        content: const Text(
          'This will remove all downloaded media files from your local device storage. This action cannot be undone.',
          style: TextStyle(color: CineStreamTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          FilledButton(
            onPressed: () {
              ref.read(downloadsListProvider.notifier).clearAll();
              Navigator.of(ctx).pop();
            },
            style: FilledButton.styleFrom(backgroundColor: CineStreamTheme.primary),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(DownloadStatus status) {
    switch (status) {
      case DownloadStatus.completed:
        return Colors.green;
      case DownloadStatus.downloading:
        return CineStreamTheme.primary;
      case DownloadStatus.waiting:
        return Colors.amber;
      case DownloadStatus.paused:
        return Colors.orange;
      case DownloadStatus.failed:
        return Colors.redAccent;
      case DownloadStatus.cancelled:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(downloadsListProvider);
    final downloadedBytes = ref.watch(downloadedBytesProvider).value ?? 0;

    final filteredTasks = tasks.where((t) {
      if (_selectedFilter == 'movies') return t.mediaType == 'movie';
      if (_selectedFilter == 'shows') return t.mediaType == 'tv';
      return true;
    }).toList();

    return Theme(
      data: CineStreamTheme.darkTheme,
      child: Scaffold(
        backgroundColor: CineStreamTheme.background,
        appBar: AppBar(
          backgroundColor: CineStreamTheme.surface,
          leading: IconButton(
            icon: const Icon(FluentIcons.chevron_left_24_regular),
            onPressed: () =>
                context.canPop() ? context.pop() : context.go(CineStreamRoutes.home),
          ),
          title: const Text(
            'Downloads',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          ),
          actions: [
            if (tasks.isNotEmpty)
              IconButton(
                tooltip: 'Clear All Downloads',
                icon: const Icon(FluentIcons.delete_24_regular),
                onPressed: () => _confirmClearAll(context),
              ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(CineStreamConstants.spacing16),
          children: [
            // Storage Information Card
            Container(
              padding: const EdgeInsets.all(CineStreamConstants.spacing16),
              decoration: BoxDecoration(
                color: CineStreamTheme.card,
                borderRadius: CineStreamConstants.borderRadiusMd,
                border: Border.all(color: Colors.white10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            FluentIcons.storage_24_regular,
                            size: 18,
                            color: CineStreamTheme.primary,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Local Offline Storage',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        CineStreamStorageMonitor.formatBytes(downloadedBytes),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: CineStreamTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: (downloadedBytes / (10 * 1024 * 1024 * 1024)).clamp(0.01, 1.0),
                      backgroundColor: Colors.white12,
                      color: CineStreamTheme.primary,
                      minHeight: 6,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: CineStreamConstants.spacing16),

            // Legal DRM Notice Box
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black38,
                borderRadius: CineStreamConstants.borderRadiusSm,
                border: Border.all(color: Colors.white12),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    FluentIcons.shield_checkmark_24_regular,
                    size: 18,
                    color: Colors.white70,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Content Protection (DRM): CineStream complies with intellectual property standards. Streaming embeds (e.g. CineSrc) do not permit offline extraction. Only authorized content sources support local file downloads.',
                      style: TextStyle(
                        fontSize: 11,
                        color: CineStreamTheme.textMuted,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: CineStreamConstants.spacing16),

            // Filter Selector
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'all', label: Text('All')),
                ButtonSegment(value: 'movies', label: Text('Movies')),
                ButtonSegment(value: 'shows', label: Text('TV Shows')),
              ],
              selected: {_selectedFilter},
              onSelectionChanged: (newSelection) {
                setState(() => _selectedFilter = newSelection.first);
              },
            ),
            const SizedBox(height: CineStreamConstants.spacing16),

            // Tasks List OR Empty State
            if (filteredTasks.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        FluentIcons.arrow_download_24_regular,
                        size: 54,
                        color: CineStreamTheme.textMuted,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'No Downloads Yet',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Authorized movies and shows downloaded for offline viewing will appear here.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: CineStreamTheme.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...filteredTasks.map((task) {
                final posterUrl = CineStreamUtils.resolvePosterUrl(task.posterPath) ??
                    CineStreamConstants.fallbackMovieImages.first;
                final statusColor = _getStatusColor(task.status);

                return Card(
                  color: CineStreamTheme.card,
                  margin: const EdgeInsets.only(bottom: CineStreamConstants.spacing12),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            SizedBox(
                              width: 75,
                              height: 52,
                              child: MoviePosterImage(imageUrl: posterUrl),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    task.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: statusColor.withValues(alpha: 0.2),
                                          borderRadius: BorderRadius.circular(4),
                                          border: Border.all(
                                            color: statusColor,
                                            width: 0.6,
                                          ),
                                        ),
                                        child: Text(
                                          task.status.name.toUpperCase(),
                                          style: TextStyle(
                                            fontSize: 9,
                                            fontWeight: FontWeight.w900,
                                            color: statusColor,
                                          ),
                                        ),
                                      ),
                                      if (task.totalBytes > 0) ...[
                                        const SizedBox(width: 8),
                                        Text(
                                          CineStreamStorageMonitor.formatBytes(
                                            task.bytesDownloaded > 0
                                                ? task.bytesDownloaded
                                                : task.totalBytes,
                                          ),
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: CineStreamTheme.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Remove',
                              icon: const Icon(
                                FluentIcons.dismiss_24_regular,
                                size: 18,
                                color: Colors.white54,
                              ),
                              onPressed: () {
                                ref
                                    .read(downloadsListProvider.notifier)
                                    .removeTask(task.id);
                              },
                            ),
                          ],
                        ),
                        if (task.isDownloading) ...[
                          const SizedBox(height: 10),
                          LinearProgressIndicator(
                            value: task.progress,
                            color: CineStreamTheme.primary,
                            backgroundColor: Colors.white12,
                          ),
                        ],
                        if (task.errorMessage != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            task.errorMessage!,
                            style: const TextStyle(
                              color: Colors.redAccent,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
