import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:soundwave/movies/core/constants/cinestream_constants.dart';
import 'package:soundwave/movies/core/theme/cinestream_theme.dart';
import 'package:soundwave/movies/routing/cinestream_routes.dart';
import 'package:soundwave/movies/widgets/close_button.dart';
import 'package:soundwave/movies/widgets/movie_poster_image.dart';

/// CineStream TV Series / Episodes Page.
class CineStreamEpisodesPage extends StatelessWidget {
  const CineStreamEpisodesPage({super.key});

  static const List<String> _episodes = [
    'Chapter One: The Hellfire Club',
    'Chapter Two: Vecna’s Curse',
    'Chapter Three: The Monster and the Superhero',
    'Chapter Four: Dear Billy',
    'Chapter Five: The Nina Project',
    'Chapter Six: The Dive',
  ];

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
            onPressed: () => context.canPop() ? context.pop() : context.go(CineStreamRoutes.home),
          ),
          title: const Text('Stranger Things'),
          actions: [
            MovieCloseButton(onPressed: () => confirmMovieCloseApp(context)),
          ],
        ),
        body: ListView.separated(
          padding: const EdgeInsets.all(CineStreamConstants.spacing16),
          itemCount: _episodes.length,
          separatorBuilder: (_, __) => const SizedBox(height: CineStreamConstants.spacing12),
          itemBuilder: (context, index) {
            final imageUrl = CineStreamConstants.fallbackMovieImages[
                index % CineStreamConstants.fallbackMovieImages.length];

            return Card(
              color: CineStreamTheme.card,
              child: ListTile(
                contentPadding: const EdgeInsets.all(12),
                leading: SizedBox(
                  width: 90,
                  height: 60,
                  child: MoviePosterImage(
                    imageUrl: imageUrl,
                  ),
                ),
                title: Text(
                  '${index + 1}. ${_episodes[index]}',
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  '${50 + index * 4}m  •  Season 4',
                  style: const TextStyle(color: CineStreamTheme.textSecondary, fontSize: 12),
                ),
                trailing: IconButton(
                  icon: const Icon(FluentIcons.arrow_download_24_regular),
                  onPressed: () {},
                ),
                onTap: () => context.go(CineStreamRoutes.player),
              ),
            );
          },
        ),
      ),
    );
  }
}
