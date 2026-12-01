import 'package:flutter_dotenv/flutter_dotenv.dart';

class Environment {
  static String theMovieDbKey = dotenv.env['THE_MOVIEDB_KEY'] ?? '';
  static String get tmdbBearerToken => dotenv.env['TMDB_BEARER_TOKEN'] ?? '';
}
