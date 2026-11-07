# Movie List

A Flutter app that reads `assets/movies.json`, lists the movies from the
highest IMDb rating down, searches them by name, and opens a page with the
details of each movie.

## Features

- Home page: a `ListView` of every movie with its poster, title, genre and
  rating, sorted by `imdbRating` from high to low. Movies marked "N/A" go last.
- `FutureBuilder` waits for the movies to load, then shows the list.
- Search bar: finds movies whose name contains the text, ignoring case, like
  SQL's `ILIKE '%text%'`. "vatar" finds "Avatar". `%` matches any run of
  characters and `_` matches one, as in SQL.
- Movie page: the poster, plot, and up to 14 details (year, release date,
  rating, runtime, genre, director, writer, actors, language, country,
  awards, Metascore, votes, seasons) plus stills. It scrolls with a scroll
  bar, and the app bar shows the movie's name and a back button.
- `Movie` class with the four required fields, the positional constructor,
  `fromJson` and `toJson`.

## Bonus

- Database: on Android and iOS the movies are copied from the JSON file into
  a SQLite database on the first start, and every list after that is a SQL
  query (`ORDER BY rating DESC`, `title LIKE '%text%'`). It uses the
  [sqflite](https://pub.dev/packages/sqflite) package. On the web and Windows,
  where sqflite does not run, the app reads the JSON file instead.
- Navigation transitions: the poster flies from the list to the movie page
  (`Hero`), and each platform gets its own page transition.
- Back navigation: the app bar back button, the Android back gesture with the
  predictive back animation, and the iOS swipe from the left edge.
- Animated overscroll: lists stretch on Android and bounce on iOS, even when
  they are shorter than the screen.

## Run

```bash
flutter pub get
flutter run
flutter test
```

Posters and stills load from the links in the JSON file, so the app needs the
internet for images. A few of those links no longer work, and those movies
show a placeholder with their name.

## Structure

| Path | What it holds |
| --- | --- |
| `assets/movies.json` | The movies file given with the subject |
| `lib/models/movie.dart` | `Movie`, `fromJson`, and the rating sort |
| `lib/data/` | The JSON source, the SQLite source, and the ILIKE match |
| `lib/screens/` | Home page and movie page |
| `lib/widgets/` | Poster with placeholder, and the overscroll behavior |
| `test/widget_test.dart` | Tests for sorting, search, navigation and overflow |
