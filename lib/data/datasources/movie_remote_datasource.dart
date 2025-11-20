import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/errors/failures.dart';
import '../models/movie_model.dart';

abstract class MovieRemoteDataSource {
  Future<List<MovieModel>> getPopularMovies(int page);
  Future<List<MovieModel>> searchMovies(String query);
}

class MovieRemoteDataSourceImpl implements MovieRemoteDataSource {
  final Dio client;

  MovieRemoteDataSourceImpl({required this.client});

  @override
  Future<List<MovieModel>> getPopularMovies(int page) async {
    try {
      final response = await client.get(
        '${ApiConstants.baseUrl}/movie/popular',
        queryParameters: {
          'api_key': ApiConstants.apiKey,
          'page': page,
        },
      );

      if (response.statusCode == 200) {
        final List results = response.data['results'];
        return results.map((json) => MovieModel.fromJson(json)).toList();
      } else {
        throw ServerFailure('Failed to fetch movies');
      }
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<List<MovieModel>> searchMovies(String query) async {
    try {
      final response = await client.get(
        '${ApiConstants.baseUrl}/search/movie',
        queryParameters: {
          'api_key': ApiConstants.apiKey,
          'query': query,
        },
      );

      if (response.statusCode == 200) {
        final List results = response.data['results'];
        return results.map((json) => MovieModel.fromJson(json)).toList();
      } else {
        throw ServerFailure('Failed to search movies');
      }
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }
}