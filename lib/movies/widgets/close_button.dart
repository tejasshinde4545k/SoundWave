import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Close button for CineStream screens.
class MovieCloseButton extends StatelessWidget {
  const MovieCloseButton({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Close app',
      onPressed: onPressed,
      icon: const Icon(FluentIcons.dismiss_24_regular),
    );
  }
}

/// Confirmation dialog to safely exit or pop.
Future<void> confirmMovieCloseApp(BuildContext context) async {
  final shouldClose = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Close app?'),
      content: const Text('Do you want to close the app?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Close'),
        ),
      ],
    ),
  );
  if (shouldClose == true) {
    await SystemNavigator.pop();
  }
}

