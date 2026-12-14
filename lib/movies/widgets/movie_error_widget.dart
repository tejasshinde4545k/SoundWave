import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:soundwave/movies/core/constants/cinestream_constants.dart';
import 'package:soundwave/movies/core/theme/cinestream_theme.dart';

/// Standard error display widget with retry button.
class MovieErrorWidget extends StatelessWidget {
  const MovieErrorWidget({
    required this.error,
    this.onRetry,
    super.key,
  });

  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(CineStreamConstants.spacing24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              FluentIcons.error_circle_24_regular,
              size: 48,
              color: CineStreamTheme.primary,
            ),
            const SizedBox(height: CineStreamConstants.spacing16),
            Text(
              'Oops! Something went wrong',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: CineStreamConstants.spacing8),
            Text(
              error.toString().replaceFirst(RegExp(r'^[A-Za-z0-9_]+:\s*'), ''),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: CineStreamTheme.textSecondary,
                  ),
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: CineStreamConstants.spacing20),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(FluentIcons.arrow_clockwise_24_regular, size: 18),
                label: const Text('Try Again'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
