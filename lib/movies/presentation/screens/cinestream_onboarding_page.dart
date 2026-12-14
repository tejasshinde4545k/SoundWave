import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:soundwave/movies/core/constants/cinestream_constants.dart';
import 'package:soundwave/movies/core/theme/cinestream_theme.dart';
import 'package:soundwave/movies/routing/cinestream_routes.dart';
import 'package:soundwave/movies/widgets/close_button.dart';

/// CineStream Welcome / Onboarding Screen.
///
/// CineStream is 100% open-access: No sign-in or account registration required.
/// Tapping "Start Watching" navigates directly to the CineStream Home screen.
class CineStreamOnboardingPage extends StatelessWidget {
  const CineStreamOnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) confirmMovieCloseApp(context);
      },
      child: Theme(
        data: CineStreamTheme.darkTheme,
        child: Scaffold(
          backgroundColor: CineStreamTheme.background,
          body: SafeArea(
            child: Stack(
              children: [
                Positioned(
                  top: CineStreamConstants.spacing12,
                  right: CineStreamConstants.spacing12,
                  child: MovieCloseButton(
                    onPressed: () => confirmMovieCloseApp(context),
                  ),
                ),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 500),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: CineStreamConstants.spacing24,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: CineStreamTheme.primary,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  FluentIcons.play_24_filled,
                                  color: Colors.white,
                                  size: 32,
                                ),
                              ),
                              const SizedBox(width: CineStreamConstants.spacing12),
                              const Text(
                                'CineStream',
                                style: TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.8,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: CineStreamConstants.spacing32),
                          const Text(
                            'Unlimited Movies,\nTV Shows & More',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              height: 1.25,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: CineStreamConstants.spacing16),
                          const Text(
                            'Free open-access streaming. No registration, no passwords, no subscriptions. Watch instantly in HD and 4K.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 15,
                              color: CineStreamTheme.textSecondary,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: CineStreamConstants.spacing40),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              onPressed: () => context.go(CineStreamRoutes.home),
                              style: CineStreamTheme.primaryButtonStyle,
                              child: const Text('Start Watching'),
                            ),
                          ),
                          const SizedBox(height: CineStreamConstants.spacing12),
                          TextButton.icon(
                            onPressed: () => context.go(CineStreamRoutes.profiles),
                            icon: const Icon(FluentIcons.person_24_regular, size: 18),
                            label: const Text('Choose Profile'),
                            style: TextButton.styleFrom(
                              foregroundColor: CineStreamTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
