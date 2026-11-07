import 'package:flutter/material.dart';

import '../data/movie_source.dart';
import '../models/movie.dart';
import '../widgets/movie_poster.dart';
import 'movie_page.dart';

/// The top rated movies, highest first, with a search bar above them.
class HomePage extends StatefulWidget {
  final MovieSource source;

  const HomePage({super.key, required this.source});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _search = TextEditingController();
  final _scroll = ScrollController();
  late Future<List<Movie>> _movies;

  @override
  void initState() {
    super.initState();
    _movies = widget.source.topRated();
  }

  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    final results = widget.source.search(query);
    setState(() {
      _movies = results;
    });
  }

  void _clear() {
    _search.clear();
    _onSearch('');
  }

  void _open(Movie movie) {
    FocusScope.of(context).unfocus();
    Navigator.pushNamed(context, MoviePage.routeName, arguments: movie);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Top rated movies'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(72),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: ListenableBuilder(
              listenable: _search,
              builder: (context, _) => SearchBar(
                controller: _search,
                hintText: 'Search by movie name',
                leading: const Icon(Icons.search),
                trailing: [
                  if (_search.text.isNotEmpty)
                    IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.close),
                      onPressed: _clear,
                    ),
                ],
                onChanged: _onSearch,
                padding: const WidgetStatePropertyAll(
                  EdgeInsets.symmetric(horizontal: 16),
                ),
              ),
            ),
          ),
        ),
      ),
      body: FutureBuilder<List<Movie>>(
        future: _movies,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _Message(
              icon: Icons.error_outline,
              text: 'Could not load the movies.\n${snapshot.error}',
            );
          }
          final movies = snapshot.data;
          if (movies == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (movies.isEmpty) {
            return _Message(
              icon: Icons.search_off,
              text: 'No movie name matches "${_search.text.trim()}".',
            );
          }
          return Scrollbar(
            controller: _scroll,
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
              itemCount: movies.length,
              itemBuilder: (context, i) =>
                  MovieTile(movie: movies[i], onTap: () => _open(movies[i])),
            ),
          );
        },
      ),
    );
  }
}

/// One row of the list: poster, title, genre and rating.
class MovieTile extends StatelessWidget {
  final Movie movie;
  final VoidCallback onTap;

  const MovieTile({super.key, required this.movie, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              Hero(
                tag: posterTag(movie),
                child: MoviePoster(movie: movie, width: 72, height: 108),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      movie.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      movie.genre,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    RatingLabel(movie: movie),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

/// A star and the IMDb rating, or "Not rated yet".
class RatingLabel extends StatelessWidget {
  final Movie movie;

  const RatingLabel({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    final rating = movie.rating;
    final colors = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          rating == null ? Icons.star_border : Icons.star,
          size: 18,
          color: rating == null ? colors.outline : Colors.amber,
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            rating == null ? 'Not rated yet' : '${movie.imdbRating} / 10',
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

String posterTag(Movie movie) => 'poster-${movie.imdbId}-${movie.title}';

class _Message extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Message({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(icon, size: 56),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
