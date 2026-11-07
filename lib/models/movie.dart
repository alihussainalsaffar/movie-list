/// One movie or series from `assets/movies.json`.
///
/// The first four fields and the positional constructor are the ones the
/// subject asks for. The rest are optional details for the movie page.
class Movie {
  final String genre;
  final String imdbRating;
  final String title;
  final String poster;

  final String imdbId;
  final String year;
  final String rated;
  final String released;
  final String runtime;
  final String director;
  final String writer;
  final String actors;
  final String plot;
  final String language;
  final String country;
  final String awards;
  final String metascore;
  final String imdbVotes;
  final String type;
  final String totalSeasons;
  final List<String> images;

  Movie(
    this.genre,
    this.imdbRating,
    this.title,
    this.poster, {
    this.imdbId = '',
    this.year = '',
    this.rated = '',
    this.released = '',
    this.runtime = '',
    this.director = '',
    this.writer = '',
    this.actors = '',
    this.plot = '',
    this.language = '',
    this.country = '',
    this.awards = '',
    this.metascore = '',
    this.imdbVotes = '',
    this.type = '',
    this.totalSeasons = '',
    this.images = const [],
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    String text(String key) => (json[key] ?? '').toString();
    return Movie(
      text('Genre'),
      text('imdbRating'),
      text('Title'),
      text('Poster'),
      imdbId: text('imdbID'),
      year: text('Year'),
      rated: text('Rated'),
      released: text('Released'),
      runtime: text('Runtime'),
      director: text('Director'),
      writer: text('Writer'),
      actors: text('Actors'),
      plot: text('Plot'),
      language: text('Language'),
      country: text('Country'),
      awards: text('Awards'),
      metascore: text('Metascore'),
      imdbVotes: text('imdbVotes'),
      type: text('Type'),
      totalSeasons: text('totalSeasons'),
      images: [for (final url in (json['Images'] as List? ?? [])) '$url'],
    );
  }

  /// The same keys as the JSON file, so a stored movie reads back the same.
  Map<String, dynamic> toJson() => {
    'Title': title,
    'Year': year,
    'Rated': rated,
    'Released': released,
    'Runtime': runtime,
    'Genre': genre,
    'Director': director,
    'Writer': writer,
    'Actors': actors,
    'Plot': plot,
    'Language': language,
    'Country': country,
    'Awards': awards,
    'Poster': poster,
    'Metascore': metascore,
    'imdbRating': imdbRating,
    'imdbVotes': imdbVotes,
    'imdbID': imdbId,
    'Type': type,
    if (totalSeasons.isNotEmpty) 'totalSeasons': totalSeasons,
    'Images': images,
  };

  /// The rating as a number, or null when the file says "N/A".
  double? get rating => double.tryParse(imdbRating);

  bool get isSeries => type == 'series';

  /// Label and value pairs for the movie page, without empty or "N/A" ones.
  List<MapEntry<String, String>> get details {
    final all = {
      'Year': year,
      'Released': released,
      'Rated': rated,
      'Runtime': runtime,
      if (isSeries) 'Seasons': totalSeasons,
      'Genre': genre,
      'Director': director,
      'Writer': writer,
      'Actors': actors,
      'Language': language,
      'Country': country,
      'Awards': awards,
      'Metascore': metascore,
      'IMDb votes': imdbVotes,
    };
    return [
      for (final entry in all.entries)
        if (_known(entry.value)) entry,
    ];
  }

  static bool _known(String value) => value.isNotEmpty && value != 'N/A';
}

/// Highest rating first. Movies without a rating go last, by title.
List<Movie> sortTopRated(Iterable<Movie> movies) {
  final list = movies.toList();
  list.sort((a, b) {
    final ra = a.rating;
    final rb = b.rating;
    if (ra != rb) {
      if (ra == null) return 1;
      if (rb == null) return -1;
      return rb.compareTo(ra);
    }
    return a.title.toLowerCase().compareTo(b.title.toLowerCase());
  });
  return list;
}
