import 'package:equatable/equatable.dart';

abstract class MoviesEvent extends Equatable {
  @override
  List<Object> get props => [];
}

class FetchMovies extends MoviesEvent {}

class SearchMovies extends MoviesEvent {
  final String query;
  SearchMovies(this.query);
}
