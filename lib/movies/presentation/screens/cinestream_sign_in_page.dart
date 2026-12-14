import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:soundwave/movies/core/constants/cinestream_constants.dart';
import 'package:soundwave/movies/core/theme/cinestream_theme.dart';
import 'package:soundwave/movies/routing/cinestream_routes.dart';
import 'package:soundwave/movies/widgets/close_button.dart';

/// Informational Open-Access Screen preserved for backward compatibility.
///
/// Authentication is completely disabled in CineStream: anyone can stream directly without logging in.
class CineStreamSignInPage extends StatelessWidget {
  const CineStreamSignInPage({super.key});

  @override
  Widget build(BuildContext context) {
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
          actions: [
            MovieCloseButton(onPressed: () => confirmMovieCloseApp(context)),
          ],
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: CineStreamConstants.spacing24,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: CineStreamTheme.primary,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          FluentIcons.play_24_filled,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: CineStreamConstants.spacing8),
                      const Text(
                        'CineStream',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: CineStreamConstants.spacing32),
                  const Icon(
                    FluentIcons.lock_open_24_regular,
                    size: 56,
                    color: CineStreamTheme.primary,
                  ),
                  const SizedBox(height: CineStreamConstants.spacing16),
                  const Text(
                    'Open Access',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: CineStreamConstants.spacing12),
                  const Text(
                    'No login or password needed. All movies and TV shows are free to stream right away.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: CineStreamTheme.textSecondary,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: CineStreamConstants.spacing32),
                  FilledButton(
                    onPressed: () => context.go(CineStreamRoutes.home),
                    style: CineStreamTheme.primaryButtonStyle,
                    child: const Text('Start Streaming'),
                  ),
                  const SizedBox(height: CineStreamConstants.spacing12),
                  OutlinedButton(
                    onPressed: () => context.go(CineStreamRoutes.profiles),
                    child: const Text('Manage Local Profiles'),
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
