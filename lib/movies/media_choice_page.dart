import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundwave/services/router_service.dart';

class MediaChoicePage extends StatelessWidget {
  const MediaChoicePage({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    FluentIcons.sparkle_24_filled,
                    size: 56,
                    color: scheme.primary,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'What do you want to enjoy?',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Choose your experience',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 32),
                  _ChoiceCard(
                    icon: FluentIcons.music_note_2_24_filled,
                    title: 'Music',
                    subtitle: 'Listen to songs and playlists',
                    onTap: () => context.go(NavigationManager.homePath),
                  ),
                  const SizedBox(height: 12),
                  _ChoiceCard(
                    icon: FluentIcons.movies_and_tv_24_filled,
                    title: 'Movies',
                    subtitle: 'Discover what to watch',
                    onTap: () => context.go(NavigationManager.movieLandingPath),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Icon(icon, size: 32),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(FluentIcons.chevron_right_24_regular),
        onTap: onTap,
      ),
    );
  }
}
