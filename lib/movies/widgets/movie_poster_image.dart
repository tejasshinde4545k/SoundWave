import 'package:cached_network_image/cached_network_image.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:soundwave/movies/core/constants/cinestream_constants.dart';
import 'package:soundwave/movies/core/theme/cinestream_theme.dart';

/// Standardized poster / backdrop image loader with cached network image.
class MoviePosterImage extends StatelessWidget {
  const MoviePosterImage({
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    super.key,
  });

  final String? imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final effectiveRadius = borderRadius ?? CineStreamConstants.borderRadiusSm;
    final url = imageUrl?.trim();

    if (url == null || url.isEmpty) {
      return ClipRRect(
        borderRadius: effectiveRadius,
        child: Container(
          width: width,
          height: height,
          color: CineStreamTheme.card,
          child: const Center(
            child: Icon(
              FluentIcons.image_off_24_regular,
              color: CineStreamTheme.textMuted,
              size: 28,
            ),
          ),
        ),
      );
    }

    return ClipRRect(
      borderRadius: effectiveRadius,
      child: CachedNetworkImage(
        imageUrl: url,
        width: width,
        height: height,
        fit: fit,
        placeholder: (context, _) => Container(
          width: width,
          height: height,
          color: CineStreamTheme.card,
          child: const Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: CineStreamTheme.primary,
              ),
            ),
          ),
        ),
        errorWidget: (context, _, __) => Container(
          width: width,
          height: height,
          color: CineStreamTheme.card,
          child: const Center(
            child: Icon(
              FluentIcons.image_off_24_regular,
              color: CineStreamTheme.textMuted,
              size: 28,
            ),
          ),
        ),
      ),
    );
  }
}
