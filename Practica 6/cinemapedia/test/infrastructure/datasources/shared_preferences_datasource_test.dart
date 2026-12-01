import 'package:cinemapedia/domain/entities/movie.dart';
import 'package:cinemapedia/infrastructure/datasources/shared_preferences_datasource.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('stores and loads a favorite movie', () async {
    final datasource = SharedPreferencesDatasource();
    final movie = Movie(
      adult: false,
      backdropPath: '/backdrop.jpg',
      genreIds: ['18'],
      id: 123,
      originalLanguage: 'en',
      originalTitle: 'Example',
      overview: 'A sample movie',
      popularity: 12.5,
      posterPath: '/poster.jpg',
      releaseDate: DateTime(2024, 1, 2),
      title: 'Example',
      video: false,
      voteAverage: 7.5,
      voteCount: 100,
    );

    await datasource.toggleFavorite(movie);

    final favorites = await datasource.loadMovies();
    expect(favorites, hasLength(1));
    expect(favorites.single.id, movie.id);
    expect(favorites.single.genreIds, movie.genreIds);
    expect(favorites.single.releaseDate, movie.releaseDate);
    expect(await datasource.isMovieFavorite(movie.id), isTrue);
  });

  test('removes a movie when toggled twice', () async {
    final datasource = SharedPreferencesDatasource();
    final movie = Movie(
      adult: false,
      backdropPath: '',
      genreIds: [],
      id: 123,
      originalLanguage: 'en',
      originalTitle: 'Example',
      overview: '',
      popularity: 0,
      posterPath: '',
      releaseDate: DateTime(2024),
      title: 'Example',
      video: false,
      voteAverage: 0,
      voteCount: 0,
    );

    await datasource.toggleFavorite(movie);
    await datasource.toggleFavorite(movie);

    expect(await datasource.loadMovies(), isEmpty);
    expect(await datasource.isMovieFavorite(movie.id), isFalse);
  });
}
