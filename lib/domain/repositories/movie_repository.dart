import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/movie.dart';

typedef Result<T> = Future<Either<Failure, T>>;

abstract class MovieRepository {
  Future<Either<Failure, List<Movie>>> getPopularMovies(int page);
  Future<Either<Failure, List<Movie>>> searchMovies(String query);
  Future<Either<Failure, List<Movie>>> getFavorites();
  Future<Either<Failure, void>> toggleFavorite(Movie movie);
  Future<bool> isFavorite(int movieId);
}