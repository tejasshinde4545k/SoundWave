import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:soundwave/movies/core/constants/cinestream_constants.dart';
import 'package:soundwave/movies/core/theme/cinestream_theme.dart';
import 'package:soundwave/movies/presentation/providers/cinestream_providers.dart';
import 'package:soundwave/movies/routing/cinestream_routes.dart';
import 'package:soundwave/movies/services/downloads/download_providers.dart';
import 'package:soundwave/movies/services/downloads/storage_monitor.dart';
import 'package:soundwave/movies/services/notifications/notification_providers.dart';

/// Comprehensive CineStream Settings Screen covering General, Playback,
/// Notifications, Storage, Privacy, and TMDB Attribution.
class CineStreamSettingsPage extends ConsumerStatefulWidget {
  const CineStreamSettingsPage({super.key});

  @override
  ConsumerState<CineStreamSettingsPage> createState() =>
      _CineStreamSettingsPageState();
}

class _CineStreamSettingsPageState extends ConsumerState<CineStreamSettingsPage> {
  int _cacheSizeBytes = 0;
  bool _isLoadingCache = true;

  @override
  void initState() {
    super.initState();
    _loadCacheSize();
  }

  Future<void> _loadCacheSize() async {
    final storage = ref.read(cineStreamStorageServiceProvider);
    final size = await storage.getMetadataCacheSizeBytes();
    if (mounted) {
      setState(() {
        _cacheSizeBytes = size;
        _isLoadingCache = false;
      });
    }
  }

  void _showConfirmDialog({
    required String title,
    required String message,
    required VoidCallback onConfirm,
  }) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: CineStreamTheme.card,
        title: Text(title, style: const TextStyle(color: Colors.white)),
        content: Text(
          message,
          style: const TextStyle(color: CineStreamTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              onConfirm();
            },
            style: FilledButton.styleFrom(
              backgroundColor: CineStreamTheme.primary,
            ),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeProfile = ref.watch(activeProfileProvider);
    final autoplayNext = ref.watch(autoplayNextProvider);
    final orientation = ref.watch(preferredOrientationProvider);
    final subtitlesEnabled = ref.watch(subtitlesEnabledProvider);
    final notifSettings = ref.watch(notificationSettingsProvider);
    final downloadedBytes = ref.watch(downloadedBytesProvider).value ?? 0;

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
            'Settings',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: CineStreamConstants.spacing16,
            vertical: CineStreamConstants.spacing16,
          ),
          children: [
            // Active Profile Banner
            Container(
              padding: const EdgeInsets.all(CineStreamConstants.spacing16),
              decoration: BoxDecoration(
                color: CineStreamTheme.card,
                borderRadius: CineStreamConstants.borderRadiusMd,
                border: Border.all(color: Colors.white10),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: activeProfile.isKidsMode
                        ? Colors.amber
                        : CineStreamTheme.primary,
                    child: Text(
                      activeProfile.name.isNotEmpty
                          ? activeProfile.name[0].toUpperCase()
                          : 'U',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: activeProfile.isKidsMode ? Colors.black : Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          activeProfile.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          activeProfile.isKidsMode
                              ? 'Kids Profile • Safe Content'
                              : 'Standard Open-Access Profile',
                          style: const TextStyle(
                            fontSize: 12,
                            color: CineStreamTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton(
                    onPressed: () => context.go(CineStreamRoutes.profiles),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white24),
                    ),
                    child: const Text('Switch'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: CineStreamConstants.spacing24),

            // Section: Playback
            _buildSectionHeader('Playback'),
            SwitchListTile(
              title: const Text('Autoplay Next Episode'),
              subtitle: const Text(
                'Automatically start the next episode when current finishes',
                style: TextStyle(color: CineStreamTheme.textSecondary, fontSize: 12),
              ),
              value: autoplayNext,
              activeTrackColor: CineStreamTheme.primary,
              onChanged: (_) {
                ref.read(autoplayNextProvider.notifier).toggle();
              },
            ),
            ListTile(
              title: const Text('Preferred Orientation'),
              subtitle: Text(
                'Current: ${orientation.toUpperCase()}',
                style: const TextStyle(
                  color: CineStreamTheme.textSecondary,
                  fontSize: 12,
                ),
              ),
              trailing: DropdownButton<String>(
                value: orientation,
                dropdownColor: CineStreamTheme.card,
                underline: const SizedBox.shrink(),
                style: const TextStyle(color: Colors.white),
                items: const [
                  DropdownMenuItem(value: 'auto', child: Text('Auto-Rotate')),
                  DropdownMenuItem(value: 'landscape', child: Text('Landscape')),
                  DropdownMenuItem(value: 'portrait', child: Text('Portrait')),
                ],
                onChanged: (val) {
                  if (val != null) {
                    ref.read(preferredOrientationProvider.notifier).setOrientation(val);
                  }
                },
              ),
            ),
            SwitchListTile(
              title: const Text('Subtitles'),
              subtitle: const Text(
                'Enable subtitles by default where available in player',
                style: TextStyle(color: CineStreamTheme.textSecondary, fontSize: 12),
              ),
              value: subtitlesEnabled,
              activeTrackColor: CineStreamTheme.primary,
              onChanged: (_) {
                ref.read(subtitlesEnabledProvider.notifier).toggle();
              },
            ),
            const Divider(color: Colors.white12, height: 32),

            // Section: Notifications
            _buildSectionHeader('Local Notifications'),
            SwitchListTile(
              title: const Text('Allow Notifications'),
              subtitle: const Text(
                'Receive local release alerts and watchlist updates',
                style: TextStyle(color: CineStreamTheme.textSecondary, fontSize: 12),
              ),
              value: notifSettings['enabled'] as bool? ?? true,
              activeTrackColor: CineStreamTheme.primary,
              onChanged: (val) {
                ref.read(notificationSettingsProvider.notifier).setEnabled(val);
                if (val) {
                  ref.read(notificationServiceProvider).requestPermissions();
                }
              },
            ),
            if (notifSettings['enabled'] as bool? ?? true) ...[
              CheckboxListTile(
                title: const Text('New Movie Releases'),
                value: notifSettings['newReleases'] as bool? ?? true,
                activeColor: CineStreamTheme.primary,
                onChanged: (_) {
                  ref
                      .read(notificationSettingsProvider.notifier)
                      .toggleCategory('newReleases');
                },
              ),
              CheckboxListTile(
                title: const Text('Watchlist Reminders'),
                value: notifSettings['watchlistReminders'] as bool? ?? true,
                activeColor: CineStreamTheme.primary,
                onChanged: (_) {
                  ref
                      .read(notificationSettingsProvider.notifier)
                      .toggleCategory('watchlistReminders');
                },
              ),
              CheckboxListTile(
                title: const Text('Continue Watching Reminders'),
                value: notifSettings['continueWatchingReminders'] as bool? ?? true,
                activeColor: CineStreamTheme.primary,
                onChanged: (_) {
                  ref
                      .read(notificationSettingsProvider.notifier)
                      .toggleCategory('continueWatchingReminders');
                },
              ),
            ],
            const Divider(color: Colors.white12, height: 32),

            // Section: Storage & Cache
            _buildSectionHeader('Storage & Cache'),
            ListTile(
              title: const Text('Metadata Cache Size'),
              subtitle: Text(
                _isLoadingCache
                    ? 'Calculating...'
                    : CineStreamStorageMonitor.formatBytes(_cacheSizeBytes),
                style: const TextStyle(
                  color: CineStreamTheme.textSecondary,
                  fontSize: 12,
                ),
              ),
              trailing: TextButton(
                onPressed: () async {
                  final storage = ref.read(cineStreamStorageServiceProvider);
                  await storage.clearTemporaryCache();
                  await _loadCacheSize();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Temporary API cache cleared.'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  }
                },
                child: const Text('Clear Cache'),
              ),
            ),
            ListTile(
              title: const Text('Offline Downloads Size'),
              subtitle: Text(
                CineStreamStorageMonitor.formatBytes(downloadedBytes),
                style: const TextStyle(
                  color: CineStreamTheme.textSecondary,
                  fontSize: 12,
                ),
              ),
              trailing: TextButton(
                onPressed: () => context.go(CineStreamRoutes.downloads),
                child: const Text('Manage'),
              ),
            ),
            const Divider(color: Colors.white12, height: 32),

            // Section: Privacy & Data
            _buildSectionHeader('Privacy & Local Data'),
            ListTile(
              title: const Text('Clear Search History'),
              subtitle: const Text(
                'Remove recent search queries for this profile',
                style: TextStyle(color: CineStreamTheme.textSecondary, fontSize: 12),
              ),
              onTap: () {
                _showConfirmDialog(
                  title: 'Clear Search History?',
                  message: 'This will erase all saved search keywords.',
                  onConfirm: () {
                    ref.read(searchHistoryProvider.notifier).clearAll();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Search history cleared.')),
                    );
                  },
                );
              },
            ),
            ListTile(
              title: const Text('Clear Playback History'),
              subtitle: const Text(
                'Erase all watch history and continue watching progress',
                style: TextStyle(color: CineStreamTheme.textSecondary, fontSize: 12),
              ),
              onTap: () {
                _showConfirmDialog(
                  title: 'Clear Playback History?',
                  message:
                      'This will reset Continue Watching and watch records for this profile.',
                  onConfirm: () {
                    ref.read(playbackHistoryProvider.notifier).clearHistory();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Playback history cleared.')),
                    );
                  },
                );
              },
            ),
            Container(
              margin: const EdgeInsets.symmetric(vertical: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black38,
                borderRadius: CineStreamConstants.borderRadiusSm,
                border: Border.all(color: Colors.white12),
              ),
              child: const Text(
                'Privacy Guarantee: CineStream is 100% open-access with no login. Your watch history, watchlist, and preferences stay on your local device only and are never transmitted to external servers.',
                style: TextStyle(
                  color: CineStreamTheme.textMuted,
                  fontSize: 11,
                  height: 1.4,
                ),
              ),
            ),
            const Divider(color: Colors.white12, height: 32),

            // Section: About
            _buildSectionHeader('About CineStream'),
            const ListTile(
              title: Text('Application Version'),
              subtitle: Text(
                'CineStream v1.0.0 (Release 1)',
                style: TextStyle(color: CineStreamTheme.textSecondary, fontSize: 12),
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(vertical: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: CineStreamTheme.card,
                borderRadius: CineStreamConstants.borderRadiusSm,
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'TMDB Attribution',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontSize: 13,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'This product uses the TMDB API but is not endorsed or certified by TMDB. Movie and TV show posters, metadata, and cast information are provided courtesy of The Movie Database (TMDB).',
                    style: TextStyle(
                      color: CineStreamTheme.textSecondary,
                      fontSize: 11,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: CineStreamConstants.spacing32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: CineStreamConstants.spacing8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
          color: CineStreamTheme.primary,
        ),
      ),
    );
  }
}
