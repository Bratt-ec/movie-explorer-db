
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moviedb_app/domain/entities/movie.dart';
import 'package:moviedb_app/domain/repositories/movie_repository.dart';

abstract class FavoritesEvent extends Equatable {
  @override
  List<Object> get props => [];
}
class LoadFavorites extends FavoritesEvent {}
class ToggleFavoriteEvent extends FavoritesEvent {
  final Movie movie;
  ToggleFavoriteEvent(this.movie);
}

abstract class FavoritesState extends Equatable {
  @override
  List<Object> get props => [];
}
class FavoritesInitial extends FavoritesState {}
class FavoritesLoading extends FavoritesState {}
class FavoritesLoaded extends FavoritesState {
  final List<Movie> movies;
  FavoritesLoaded(this.movies);
  @override
  List<Object> get props => [movies];
}
class FavoritesError extends FavoritesState {
  final String message;
  FavoritesError(this.message);
}

class FavoritesBloc extends Bloc<FavoritesEvent, FavoritesState> {
  final MovieRepository repository;

  FavoritesBloc({required this.repository}) : super(FavoritesInitial()) {
    on<LoadFavorites>((event, emit) async {
      emit(FavoritesLoading());
      final result = await repository.getFavorites();
      result.fold(
        (failure) => emit(FavoritesError(failure.message)),
        (movies) => emit(FavoritesLoaded(movies)),
      );
    });

    on<ToggleFavoriteEvent>((event, emit) async {
      await repository.toggleFavorite(event.movie);
      add(LoadFavorites());
    });
  }
}