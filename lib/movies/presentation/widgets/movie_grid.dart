import 'package:flutter/material.dart';
import 'package:soundwave/movies/core/constants/cinestream_constants.dart';
import 'package:soundwave/movies/domain/entities/movie_entity.dart';
import 'package:soundwave/movies/presentation/widgets/movie_card.dart';

/// Grid widget displaying a collection of movies.
class MovieGridWidget extends StatelessWidget {
  const MovieGridWidget({
    required this.movies,
    this.onMovieTap,
    this.physics,
    this.shrinkWrap = false,
    super.key,
  });

  final List<MovieEntity> movies;
  final void Function(MovieEntity movie)? onMovieTap;
  final ScrollPhysics? physics;
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        var crossAxisCount = 2;
        if (width > 900) {
          crossAxisCount = 5;
        } else if (width > 600) {
          crossAxisCount = 4;
        } else if (width > 420) {
          crossAxisCount = 3;
        }

        return GridView.builder(
          physics: physics,
          shrinkWrap: shrinkWrap,
          itemCount: movies.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            childAspectRatio: 0.62,
            crossAxisSpacing: CineStreamConstants.spacing12,
            mainAxisSpacing: CineStreamConstants.spacing16,
          ),
          itemBuilder: (context, index) {
            final movie = movies[index];
            return MovieCard(
              movie: movie,
              onTap: () => onMovieTap?.call(movie),
            );
          },
        );
      },
    );
  }
}
