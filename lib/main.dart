import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

import 'data/movie_source.dart';
import 'models/movie.dart';
import 'screens/home_page.dart';
import 'screens/movie_page.dart';
import 'widgets/scroll_behavior.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MovieListApp(source: MovieSource.forPlatform()));
}

/// Page transitions for each platform. Android uses the predictive back
/// animation, so the page follows the finger during the back gesture, and
/// iOS and macOS slide in from the side and can be swiped back.
const pageTransitions = PageTransitionsTheme(
  builders: {
    TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
    TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
    TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
    TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
    TargetPlatform.fuchsia: FadeForwardsPageTransitionsBuilder(),
  },
);

class MovieListApp extends StatelessWidget {
  final MovieSource source;

  const MovieListApp({super.key, required this.source});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Movie List',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFFB300),
          brightness: Brightness.dark,
        ),
        pageTransitionsTheme: pageTransitions,
      ),
      scrollBehavior: const AppScrollBehavior(),
      home: HomePage(source: source),
      onGenerateRoute: (settings) {
        final movie = settings.arguments;
        if (settings.name == MoviePage.routeName && movie is Movie) {
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => MoviePage(movie: movie),
          );
        }
        return null;
      },
      // A web address with no movie behind it, for example after a reload.
      onUnknownRoute: (settings) => MaterialPageRoute(
        settings: const RouteSettings(name: '/'),
        builder: (_) => HomePage(source: source),
      ),
    );
  }
}
