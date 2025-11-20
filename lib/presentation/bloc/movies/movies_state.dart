import 'package:equatable/equatable.dart';
import 'package:moviedb_app/domain/entities/movie.dart';


enum MoviesStatus { initial, loading, success, failure }

class MoviesState extends Equatable {
  final MoviesStatus status;
  final List<Movie> movies;
  final bool hasReachedMax;
  final String errorMessage;
  final int page;

  const MoviesState({
    this.status = MoviesStatus.initial,
    this.movies = const <Movie>[],
    this.hasReachedMax = false,
    this.errorMessage = '',
    this.page = 1,
  });

  MoviesState copyWith({
    MoviesStatus? status,
    List<Movie>? movies,
    bool? hasReachedMax,
    String? errorMessage,
    int? page,
  }) {
    return MoviesState(
      status: status ?? this.status,
      movies: movies ?? this.movies,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      errorMessage: errorMessage ?? this.errorMessage,
      page: page ?? this.page,
    );
  }

  @override
  List<Object> get props => [status, movies, hasReachedMax, errorMessage, page];
}