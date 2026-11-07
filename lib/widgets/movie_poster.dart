import 'package:flutter/material.dart';

import '../models/movie.dart';

/// The movie's poster from the internet, or a placeholder with its title
/// while it loads or when the link no longer works.
class MoviePoster extends StatelessWidget {
  final Movie movie;
  final double width;
  final double height;

  const MoviePoster({
    super.key,
    required this.movie,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final placeholder = _Placeholder(title: movie.title);
    return ClipRRect(
      borderRadius: BorderRadius.circular(width / 10),
      child: SizedBox(
        width: width,
        height: height,
        child: movie.poster.isEmpty
            ? placeholder
            : Image.network(
                movie.poster,
                fit: BoxFit.cover,
                cacheWidth: (width * 3).round(),
                loadingBuilder: (context, child, progress) =>
                    progress == null ? child : placeholder,
                errorBuilder: (context, error, stack) => placeholder,
              ),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  final String title;

  const _Placeholder({required this.title});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.primaryContainer, colors.surfaceContainerHighest],
        ),
      ),
      // The size changes while the poster flies between pages, so the title
      // shows only when there is room for it, and nothing can overflow.
      child: LayoutBuilder(
        builder: (context, box) {
          final side = box.maxWidth < box.maxHeight
              ? box.maxWidth
              : box.maxHeight;
          final showTitle = box.maxWidth > 120 && box.maxHeight > 180;
          return ClipRect(
            child: Padding(
              padding: EdgeInsets.all(side / 12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.movie_outlined,
                    size: side / 3,
                    color: colors.onPrimaryContainer,
                  ),
                  if (showTitle) ...[
                    const SizedBox(height: 8),
                    Flexible(
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: colors.onPrimaryContainer),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
