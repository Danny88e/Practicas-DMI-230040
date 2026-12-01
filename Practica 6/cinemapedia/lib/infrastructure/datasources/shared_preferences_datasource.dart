import 'dart:convert';

import 'package:cinemapedia/domain/datasources/local_storage_datasource.dart';
import 'package:cinemapedia/domain/entities/movie.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesDatasource extends LocalStorageDatasource {
  static const _favoritesKey = 'favorite_movies';

  Future<SharedPreferences> get _preferences => SharedPreferences.getInstance();

  Future<List<Movie>> _favorites() async {
    final preferences = await _preferences;
    final storedMovies = preferences.getStringList(_favoritesKey) ?? [];
    return storedMovies
        .map((movie) =>
            _movieFromJson(jsonDecode(movie) as Map<String, dynamic>))
        .toList();
  }

  Movie _movieFromJson(Map<String, dynamic> json) => Movie(
        adult: json['adult'] as bool,
        backdropPath: json['backdropPath'] as String,
        genreIds: (json['genreIds'] as List<dynamic>).cast<String>(),
        id: json['id'] as int,
        originalLanguage: json['originalLanguage'] as String,
        originalTitle: json['originalTitle'] as String,
        overview: json['overview'] as String,
        popularity: (json['popularity'] as num).toDouble(),
        posterPath: json['posterPath'] as String,
        releaseDate: DateTime.parse(json['releaseDate'] as String),
        title: json['title'] as String,
        video: json['video'] as bool,
        voteAverage: (json['voteAverage'] as num).toDouble(),
        voteCount: json['voteCount'] as int,
      );

  Map<String, dynamic> _movieToJson(Movie movie) => {
        'adult': movie.adult,
        'backdropPath': movie.backdropPath,
        'genreIds': movie.genreIds,
        'id': movie.id,
        'originalLanguage': movie.originalLanguage,
        'originalTitle': movie.originalTitle,
        'overview': movie.overview,
        'popularity': movie.popularity,
        'posterPath': movie.posterPath,
        'releaseDate': movie.releaseDate.toIso8601String(),
        'title': movie.title,
        'video': movie.video,
        'voteAverage': movie.voteAverage,
        'voteCount': movie.voteCount,
      };

  @override
  Future<bool> isMovieFavorite(int movieId) async {
    final movies = await _favorites();
    return movies.any((movie) => movie.id == movieId);
  }

  @override
  Future<void> toggleFavorite(Movie movie) async {
    final preferences = await _preferences;
    final movies = await _favorites();
    final isFavorite = movies.any((favorite) => favorite.id == movie.id);
    final updatedMovies = isFavorite
        ? movies.where((favorite) => favorite.id != movie.id)
        : [...movies, movie];

    await preferences.setStringList(
      _favoritesKey,
      updatedMovies
          .map((favorite) => jsonEncode(_movieToJson(favorite)))
          .toList(),
    );
  }

  @override
  Future<List<Movie>> loadMovies({int limit = 10, int offset = 0}) async {
    final movies = await _favorites();
    return movies.skip(offset).take(limit).toList();
  }
}
