import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/movie_model.dart';

abstract class MovieLocalDataSource {
  Future<List<MovieModel>> getFavorites();
  Future<void> saveFavorite(MovieModel movie);
  Future<void> removeFavorite(int movieId);
  Future<bool> isFavorite(int movieId);
}

const String CACHED_FAVORITES = 'CACHED_FAVORITES';

class MovieLocalDataSourceImpl implements MovieLocalDataSource {
  final SharedPreferences sharedPreferences;

  MovieLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<List<MovieModel>> getFavorites() async {
    final jsonString = sharedPreferences.getString(CACHED_FAVORITES);
    if (jsonString != null) {
      List decodeJson = json.decode(jsonString);
      return decodeJson.map((json) => MovieModel.fromJson(json)).toList();
    } else {
      return [];
    }
  }

  @override
  Future<void> saveFavorite(MovieModel movie) async {
    final favorites = await getFavorites();
    if (!favorites.any((element) => element.id == movie.id)) {
      favorites.add(movie);
      await sharedPreferences.setString(
        CACHED_FAVORITES,
        json.encode(favorites.map((e) => e.toJson()).toList()),
      );
    }
  }

  @override
  Future<void> removeFavorite(int movieId) async {
    final favorites = await getFavorites();
    favorites.removeWhere((element) => element.id == movieId);
    await sharedPreferences.setString(
      CACHED_FAVORITES,
      json.encode(favorites.map((e) => e.toJson()).toList()),
    );
  }

  @override
  Future<bool> isFavorite(int movieId) async {
    final favorites = await getFavorites();
    return favorites.any((element) => element.id == movieId);
  }
}