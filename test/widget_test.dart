import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movie_list/data/ilike.dart';
import 'package:movie_list/data/movie_source.dart';
import 'package:movie_list/main.dart';
import 'package:movie_list/models/movie.dart';
import 'package:movie_list/screens/home_page.dart';
import 'package:movie_list/screens/movie_page.dart';
import 'package:movie_list/widgets/movie_poster.dart';

List<Movie> moviesFromFile() {
  final list =
      jsonDecode(File('assets/movies.json').readAsStringSync()) as List;
  return [
    for (final item in list) Movie.fromJson(item as Map<String, dynamic>),
  ];
}

/// The real movies, kept in memory so the tests need no asset loading.
class FileMovieSource implements MovieSource {
  final _movies = sortTopRated(moviesFromFile());

  @override
  Future<List<Movie>> topRated() async => _movies;

  @override
  Future<List<Movie>> search(String query) async => [
    for (final movie in _movies)
      if (ilike(movie.title, query.trim())) movie,
  ];
}

Future<void> openApp(
  WidgetTester tester, {
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MovieListApp(source: FileMovieSource()));
  await tester.pumpAndSettle();
}

List<String> shownTitles(WidgetTester tester) => [
  for (final tile in tester.widgetList<MovieTile>(find.byType(MovieTile)))
    tile.movie.title,
];

void main() {
  test('fromJson fills the four fields of the Movie class', () {
    final avatar = moviesFromFile().first;
    expect(avatar.title, 'Avatar');
    expect(avatar.genre, 'Action, Adventure, Fantasy');
    expect(avatar.imdbRating, '7.9');
    expect(avatar.poster, startsWith('https://'));
    expect(Movie.fromJson(avatar.toJson()).toJson(), avatar.toJson());
  });

  test('ilike works like SQL ILIKE with % around the pattern', () {
    expect(ilike('Avatar', 'vatar'), isTrue);
    expect(ilike('Avatar', 'AVATAR'), isTrue);
    expect(ilike('The Wolf of Wall Street', 'wolf OF'), isTrue);
    expect(ilike('Interstellar', 'inter%lar'), isTrue);
    expect(ilike('Narcos', 'n_rcos'), isTrue);
    expect(ilike('Avatar', 'avatars'), isFalse);
    expect(ilike('Power', 'p.wer'), isFalse);
  });

  test('the JSON source sorts by rating, unrated movies last', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final movies = await JsonMovieSource().topRated();
    expect(movies.length, 16);
    final ratings = [for (final m in movies) m.rating];
    final rated = ratings.whereType<double>().toList();
    for (var i = 1; i < rated.length; i++) {
      expect(rated[i - 1], greaterThanOrEqualTo(rated[i]));
    }
    expect(ratings.skip(rated.length), everyElement(isNull));
    expect((await JsonMovieSource().search('vatar')).single.title, 'Avatar');
  });

  testWidgets('the home page lists every movie, best rated first', (
    tester,
  ) async {
    await openApp(tester);
    expect(find.byType(ListView), findsOneWidget);
    expect(find.byType(SearchBar), findsOneWidget);

    final first = tester.widget<MovieTile>(find.byType(MovieTile).first).movie;
    expect(first.rating, 9.5);
    expect(find.text(first.title), findsOneWidget);
    expect(find.text(first.genre), findsOneWidget);
    expect(find.byType(MoviePoster), findsWidgets);

    await tester.dragUntilVisible(
      find.text('Luke Cage'),
      find.byType(ListView),
      const Offset(0, -300),
    );
    expect(find.text('Not rated yet'), findsWidgets);
  });

  testWidgets('search finds names that contain the text, any case', (
    tester,
  ) async {
    await openApp(tester);
    await tester.enterText(find.byType(TextField), 'vatar');
    await tester.pumpAndSettle();
    expect(shownTitles(tester), ['Avatar']);

    await tester.enterText(find.byType(TextField), 'THE');
    await tester.pumpAndSettle();
    expect(
      shownTitles(tester),
      containsAll(['The Avengers', 'The Wolf of Wall Street']),
    );
    expect(shownTitles(tester), isNot(contains('Avatar')));

    await tester.enterText(find.byType(TextField), 'drama');
    await tester.pumpAndSettle();
    expect(find.byType(MovieTile), findsNothing);
    expect(find.textContaining('No movie name matches'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.byType(MovieTile), findsWidgets);
  });

  testWidgets('tapping a movie opens its page, and back returns', (
    tester,
  ) async {
    await openApp(tester);
    await tester.enterText(find.byType(TextField), 'interstellar');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Interstellar'));
    await tester.pumpAndSettle();

    expect(find.byType(MoviePage), findsOneWidget);
    final appBar = find.byType(AppBar);
    expect(
      find.descendant(of: appBar, matching: find.text('Interstellar')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: appBar, matching: find.byType(BackButton)),
      findsOneWidget,
    );
    for (final label in ['Year', 'Runtime', 'Director', 'Actors', 'Awards']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('2014'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(MoviePage), findsNothing);
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('no widget overflows on a small phone', (tester) async {
    await openApp(tester, size: const Size(320, 568));
    for (final movie in sortTopRated(moviesFromFile())) {
      await tester.enterText(find.byType(TextField), movie.title);
      await tester.pumpAndSettle();
      await tester.tap(
        find.byWidgetPredicate(
          (w) => w is MovieTile && w.movie.title == movie.title,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(MoviePage), findsOneWidget);
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -3000),
      );
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
    // Any overflow above would have failed the test with a layout error.
    expect(tester.takeException(), isNull);
  });

  test('every platform has a page transition', () {
    for (final platform in TargetPlatform.values) {
      expect(pageTransitions.builders[platform], isNotNull);
    }
  });
}
