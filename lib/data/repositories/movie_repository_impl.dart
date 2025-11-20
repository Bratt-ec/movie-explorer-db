import 'package:dartz/dartz.dart';
import 'package:moviedb_app/core/errors/failures.dart';
import '../../domain/repositories/movie_repository.dart';
import '../../domain/entities/movie.dart';
import '../datasources/movie_remote_datasource.dart';
import '../datasources/movie_local_datasource.dart';
import '../models/movie_model.dart';

class MovieRepositoryImpl implements MovieRepository {
  final MovieRemoteDataSource remoteDataSource;
  final MovieLocalDataSource localDataSource;

  MovieRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, List<Movie>>> getPopularMovies(int page) async {
    try {
      final remoteMovies = await remoteDataSource.getPopularMovies(page);
      return Right(remoteMovies);
    } on Failure catch (e) {
      return Left(e);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Movie>>> searchMovies(String query) async {
    try {
      final remoteMovies = await remoteDataSource.searchMovies(query);
      return Right(remoteMovies);
    } on Failure catch (e) {
      return Left(e);
    }
  }

  @override
  Future<Either<Failure, List<Movie>>> getFavorites() async {
    try {
      final localMovies = await localDataSource.getFavorites();
      return Right(localMovies);
    } on Failure catch (e) {
      return Left(e);
    }
  }

  @override
  Future<Either<Failure, void>> toggleFavorite(Movie movie) async {
    try {
      final isFav = await localDataSource.isFavorite(movie.id);
      if (isFav) {
        await localDataSource.removeFavorite(movie.id);
      } else {
        await localDataSource.saveFavorite(MovieModel.fromEntity(movie));
      }
      return const Right(null);
    } on Failure catch (e) {
      return Left(e);
    }
  }

  @override
  Future<bool> isFavorite(int movieId) async {
    return await localDataSource.isFavorite(movieId);
  }
}