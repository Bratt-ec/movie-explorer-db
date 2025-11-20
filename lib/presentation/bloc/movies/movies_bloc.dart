import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moviedb_app/domain/repositories/movie_repository.dart';
import 'package:rxdart/rxdart.dart'; // Optional: for debounce
import 'movies_event.dart';
import 'movies_state.dart';

class MoviesBloc extends Bloc<MoviesEvent, MoviesState> {
  final MovieRepository repository;

  MoviesBloc({required this.repository}) : super(const MoviesState()) {
    on<FetchMovies>(_onFetchMovies);
    on<SearchMovies>(_onSearchMovies, transformer: (events, mapper) {
      return events.debounceTime(const Duration(milliseconds: 500)).asyncExpand(mapper);
    });
  }

  Future<void> _onFetchMovies(FetchMovies event, Emitter<MoviesState> emit) async {
    if (state.hasReachedMax) return;

    if (state.status == MoviesStatus.initial) {
      final result = await repository.getPopularMovies(1);
      result.fold(
        (failure) => emit(state.copyWith(status: MoviesStatus.failure, errorMessage: failure.message)),
        (movies) => emit(state.copyWith(
          status: MoviesStatus.success,
          movies: movies,
          hasReachedMax: false,
          page: 2,
        )),
      );
      return;
    }

    final result = await repository.getPopularMovies(state.page);
    result.fold(
      (failure) => emit(state.copyWith(status: MoviesStatus.failure, errorMessage: failure.message)),
      (movies) {
        if (movies.isEmpty) {
          emit(state.copyWith(hasReachedMax: true));
        } else {
          emit(state.copyWith(
            status: MoviesStatus.success,
            movies: List.of(state.movies)..addAll(movies),
            hasReachedMax: false,
            page: state.page + 1,
          ));
        }
      },
    );
  }

  Future<void> _onSearchMovies(SearchMovies event, Emitter<MoviesState> emit) async {

    emit(state.copyWith(status: MoviesStatus.loading));
    final result = await repository.searchMovies(event.query);
    result.fold(
      (failure) => emit(state.copyWith(status: MoviesStatus.failure, errorMessage: failure.message)),
      (movies) => emit(state.copyWith(status: MoviesStatus.success, movies: movies, hasReachedMax: true)),
    );
  }
}