import 'package:flutter/material.dart';

import '../models/movie.dart';
import '../widgets/movie_poster.dart';
import 'home_page.dart';

/// Everything the file says about one movie. The app bar shows its name and
/// a back button, and the page scrolls when the details are long.
class MoviePage extends StatefulWidget {
  static const routeName = '/movie';

  final Movie movie;

  const MoviePage({super.key, required this.movie});

  @override
  State<MoviePage> createState() => _MoviePageState();
}

class _MoviePageState extends State<MoviePage> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final movie = widget.movie;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: Text(movie.title, overflow: TextOverflow.ellipsis),
      ),
      body: Scrollbar(
        controller: _scroll,
        thumbVisibility: true,
        child: SingleChildScrollView(
          controller: _scroll,
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Hero(
                      tag: posterTag(movie),
                      child: MoviePoster(movie: movie, width: 200, height: 300),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    movie.title,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(child: RatingLabel(movie: movie)),
                  const SizedBox(height: 12),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final genre in movie.genre.split(', '))
                        if (genre.isNotEmpty) Chip(label: Text(genre)),
                    ],
                  ),
                  if (movie.plot.isNotEmpty && movie.plot != 'N/A') ...[
                    const _Heading('Plot'),
                    Text(movie.plot, style: theme.textTheme.bodyLarge),
                  ],
                  const _Heading('Details'),
                  for (final detail in movie.details)
                    _DetailRow(label: detail.key, value: detail.value),
                  if (movie.images.isNotEmpty) ...[
                    const _Heading('Stills'),
                    SizedBox(
                      height: 120,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          for (final url in movie.images) _Still(url: url),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  final String text;

  const _Heading(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleLarge
            ?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(child: Text(value, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

/// A still from the movie. Broken links take no space.
class _Still extends StatelessWidget {
  final String url;

  const _Still({required this.url});

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      height: 120,
      fit: BoxFit.cover,
      cacheHeight: 360,
      frameBuilder: (context, child, frame, sync) => Padding(
        padding: const EdgeInsets.only(right: 10),
        child: ClipRRect(borderRadius: BorderRadius.circular(10), child: child),
      ),
      errorBuilder: (context, error, stack) => const SizedBox.shrink(),
    );
  }
}
