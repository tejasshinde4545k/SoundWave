import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:soundwave/movies/core/constants/cinestream_constants.dart';
import 'package:soundwave/movies/core/theme/cinestream_theme.dart';
import 'package:soundwave/movies/domain/entities/user_profile.dart';
import 'package:soundwave/movies/presentation/providers/cinestream_providers.dart';
import 'package:soundwave/movies/routing/cinestream_routes.dart';
import 'package:soundwave/movies/widgets/close_button.dart';

/// CineStream Local Profile Manager ("Who's Watching?") with genre preferences,
/// avatar customizer, and destructive action protections.
class CineStreamProfilesPage extends ConsumerWidget {
  const CineStreamProfilesPage({super.key});

  static const List<Color> avatarColors = [
    CineStreamTheme.primary,
    Color(0xFF1E88E5),
    Color(0xFFFDD835),
    Color(0xFF43A047),
    Color(0xFF8E24AA),
    Color(0xFFFB8C00),
  ];

  static const List<IconData> avatarIcons = [
    FluentIcons.person_24_filled,
    FluentIcons.people_24_filled,
    FluentIcons.animal_cat_24_filled,
    FluentIcons.star_24_filled,
    FluentIcons.heart_24_filled,
    FluentIcons.sparkle_24_filled,
  ];

  static const List<({int id, String name})> availableGenres = [
    (id: 28, name: 'Action'),
    (id: 35, name: 'Comedy'),
    (id: 18, name: 'Drama'),
    (id: 878, name: 'Sci-Fi'),
    (id: 16, name: 'Animation'),
    (id: 53, name: 'Thriller'),
    (id: 27, name: 'Horror'),
    (id: 10751, name: 'Family'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profiles = ref.watch(profilesListProvider);
    final activeProfile = ref.watch(activeProfileProvider);

    return Theme(
      data: CineStreamTheme.darkTheme,
      child: Scaffold(
        backgroundColor: CineStreamTheme.background,
        appBar: AppBar(
          backgroundColor: CineStreamTheme.background,
          leading: IconButton(
            icon: const Icon(FluentIcons.chevron_left_24_regular),
            onPressed: () => context.go(CineStreamRoutes.home),
          ),
          title: const Text(
            'Who\'s Watching?',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          actions: [
            MovieCloseButton(onPressed: () => confirmMovieCloseApp(context)),
          ],
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(CineStreamConstants.spacing24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Select a profile to customize your watchlist and recommendations.\nLong press any profile to edit settings.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: CineStreamTheme.textSecondary,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: CineStreamConstants.spacing32),
                  Wrap(
                    spacing: 24,
                    runSpacing: 24,
                    alignment: WrapAlignment.center,
                    children: [
                      ...profiles.map((profile) {
                        final isSelected = profile.id == activeProfile.id;
                        final color = avatarColors[profile.avatarIndex % avatarColors.length];
                        final icon = avatarIcons[profile.avatarIndex % avatarIcons.length];

                        return _ProfileCard(
                          profile: profile,
                          color: color,
                          icon: icon,
                          isSelected: isSelected,
                          onTap: () async {
                            await ref.read(activeProfileProvider.notifier).selectProfile(profile);
                            if (context.mounted) {
                              context.go(CineStreamRoutes.home);
                            }
                          },
                          onLongPress: () => _showEditProfileDialog(context, ref, profile),
                        );
                      }),
                      _AddProfileButton(
                        onTap: () => _showAddProfileDialog(context, ref),
                      ),
                    ],
                  ),
                  const SizedBox(height: CineStreamConstants.spacing32),
                  OutlinedButton.icon(
                    onPressed: () => context.go(CineStreamRoutes.home),
                    icon: const Icon(FluentIcons.play_24_regular, size: 18),
                    label: const Text('Continue to Home'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white24),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showAddProfileDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();
    var isKids = false;
    var selectedAvatar = 0;
    final selectedGenres = <int>{};

    showDialog<void>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: CineStreamTheme.surface,
          title: const Text('Add Profile'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: controller,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Profile Name',
                    hintText: 'e.g. Maya',
                  ),
                ),
                const SizedBox(height: CineStreamConstants.spacing16),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Kids Mode'),
                  subtitle: const Text('Only shows kid-friendly titles'),
                  value: isKids,
                  onChanged: (val) => setState(() => isKids = val),
                ),
                const SizedBox(height: CineStreamConstants.spacing12),
                const Text(
                  'Choose Avatar Style',
                  style: TextStyle(fontSize: 12, color: CineStreamTheme.textSecondary),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: List.generate(avatarColors.length, (idx) {
                    final color = avatarColors[idx];
                    final isPicked = selectedAvatar == idx;
                    return InkWell(
                      onTap: () => setState(() => selectedAvatar = idx),
                      child: CircleAvatar(
                        radius: isPicked ? 16 : 12,
                        backgroundColor: color,
                        child: isPicked
                            ? const Icon(Icons.check, size: 14, color: Colors.white)
                            : null,
                      ),
                    );
                  }),
                ),
                const SizedBox(height: CineStreamConstants.spacing16),
                const Text(
                  'Favorite Genres',
                  style: TextStyle(fontSize: 12, color: CineStreamTheme.textSecondary),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: availableGenres.map((g) {
                    final isChecked = selectedGenres.contains(g.id);
                    return FilterChip(
                      label: Text(g.name),
                      selected: isChecked,
                      selectedColor: CineStreamTheme.primary,
                      backgroundColor: CineStreamTheme.card,
                      labelStyle: TextStyle(
                        fontSize: 11,
                        color: isChecked ? Colors.white : CineStreamTheme.textSecondary,
                      ),
                      onSelected: (val) {
                        setState(() {
                          if (val) {
                            selectedGenres.add(g.id);
                          } else {
                            selectedGenres.remove(g.id);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                final name = controller.text.trim();
                if (name.isNotEmpty) {
                  final profilesNotifier = ref.read(profilesListProvider.notifier);
                  await profilesNotifier.addProfile(
                    name,
                    avatarIndex: selectedAvatar,
                    isKidsMode: isKids,
                  );
                }
                if (dialogCtx.mounted) {
                  Navigator.of(dialogCtx).pop();
                }
              },
              child: const Text('Add Profile'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditProfileDialog(
    BuildContext context,
    WidgetRef ref,
    UserProfile profile,
  ) {
    final controller = TextEditingController(text: profile.name);
    var isKids = profile.isKidsMode;
    var selectedAvatar = profile.avatarIndex;
    final selectedGenres = profile.preferredGenreIds.toSet();

    showDialog<void>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: CineStreamTheme.surface,
          title: Text('Edit "${profile.name}"'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: controller,
                  decoration: const InputDecoration(labelText: 'Profile Name'),
                ),
                const SizedBox(height: CineStreamConstants.spacing16),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Kids Mode'),
                  subtitle: const Text('Filters adult & mature content'),
                  value: isKids,
                  onChanged: (val) => setState(() => isKids = val),
                ),
                const SizedBox(height: CineStreamConstants.spacing12),
                const Text(
                  'Avatar Color',
                  style: TextStyle(fontSize: 12, color: CineStreamTheme.textSecondary),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: List.generate(avatarColors.length, (idx) {
                    final color = avatarColors[idx];
                    final isPicked = selectedAvatar == idx;
                    return InkWell(
                      onTap: () => setState(() => selectedAvatar = idx),
                      child: CircleAvatar(
                        radius: isPicked ? 16 : 12,
                        backgroundColor: color,
                        child: isPicked
                            ? const Icon(Icons.check, size: 14, color: Colors.white)
                            : null,
                      ),
                    );
                  }),
                ),
                const SizedBox(height: CineStreamConstants.spacing16),
                const Text(
                  'Preferred Genres',
                  style: TextStyle(fontSize: 12, color: CineStreamTheme.textSecondary),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: availableGenres.map((g) {
                    final isChecked = selectedGenres.contains(g.id);
                    return FilterChip(
                      label: Text(g.name),
                      selected: isChecked,
                      selectedColor: CineStreamTheme.primary,
                      backgroundColor: CineStreamTheme.card,
                      labelStyle: TextStyle(
                        fontSize: 11,
                        color: isChecked ? Colors.white : CineStreamTheme.textSecondary,
                      ),
                      onSelected: (val) {
                        setState(() {
                          if (val) {
                            selectedGenres.add(g.id);
                          } else {
                            selectedGenres.remove(g.id);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            if (ref.read(profilesListProvider).length > 1)
              TextButton(
                onPressed: () {
                  _confirmDeleteProfile(dialogCtx, ref, profile);
                },
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('Delete'),
              ),
            FilledButton(
              onPressed: () async {
                final newName = controller.text.trim();
                final updated = profile.copyWith(
                  name: newName.isNotEmpty ? newName : profile.name,
                  isKidsMode: isKids,
                  avatarIndex: selectedAvatar,
                  preferredGenreIds: selectedGenres.toList(),
                );
                await ref.read(profilesListProvider.notifier).updateProfile(updated);
                if (dialogCtx.mounted) Navigator.of(dialogCtx).pop();
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteProfile(
    BuildContext context,
    WidgetRef ref,
    UserProfile profile,
  ) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: CineStreamTheme.card,
        title: Text('Delete Profile "${profile.name}"?'),
        content: Text(
          'All watchlist items and playback history for "${profile.name}" will be deleted. This cannot be undone.',
          style: const TextStyle(color: CineStreamTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              await ref.read(profilesListProvider.notifier).deleteProfile(profile.id);
              final storage = ref.read(cineStreamStorageServiceProvider);
              await storage.resetProfileData(profile.id);
              if (ctx.mounted) Navigator.of(ctx).pop(); // close confirmation
              if (context.mounted) Navigator.of(context).pop(); // close edit dialog
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete Permanently'),
          ),
        ],
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.profile,
    required this.color,
    required this.icon,
    required this.isSelected,
    required this.onTap,
    required this.onLongPress,
  });

  final UserProfile profile;
  final Color color;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      borderRadius: CineStreamConstants.borderRadiusMd,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: SizedBox(
          width: 90,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: CineStreamConstants.borderRadiusMd,
                      border: isSelected
                          ? Border.all(color: Colors.white, width: 3)
                          : null,
                    ),
                    child: Icon(icon, color: Colors.white, size: 36),
                  ),
                  if (profile.isKidsMode)
                    Positioned(
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.amber,
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: const Text(
                          'KIDS',
                          style: TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: CineStreamConstants.spacing8),
              Text(
                profile.name,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? Colors.white : CineStreamTheme.textSecondary,
                  fontSize: 13,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddProfileButton extends StatelessWidget {
  const _AddProfileButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: CineStreamConstants.borderRadiusMd,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: SizedBox(
          width: 90,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: CineStreamTheme.card,
                  borderRadius: CineStreamConstants.borderRadiusMd,
                  border: Border.all(color: Colors.white24, width: 1.5),
                ),
                child: const Icon(
                  FluentIcons.add_24_regular,
                  color: Colors.white70,
                  size: 32,
                ),
              ),
              const SizedBox(height: CineStreamConstants.spacing8),
              const Text(
                'Add Profile',
                style: TextStyle(
                  color: CineStreamTheme.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
