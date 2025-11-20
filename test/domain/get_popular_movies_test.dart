import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dartz/dartz.dart';
import 'package:moviedb_app/domain/entities/movie.dart';
import 'package:moviedb_app/domain/repositories/movie_repository.dart';

class MockMovieRepository extends Mock implements MovieRepository {}

void main() {
  late MockMovieRepository mockMovieRepository;

  setUp(() {
    mockMovieRepository = MockMovieRepository();
  });

  const tMovies = [
    Movie(id: 1, title: 'Test Movie', overview: 'Desc', posterPath: '', releaseDate: '', voteAverage: 8.0)
  ];

  test('should get popular movies from the repository', () async {
    // arrange
    when(() => mockMovieRepository.getPopularMovies(1))
        .thenAnswer((_) async => const Right(tMovies));

    // act
    final result = await mockMovieRepository.getPopularMovies(1);

    // assert
    expect(result, const Right(tMovies));
    verify(() => mockMovieRepository.getPopularMovies(1));
    verifyNoMoreInteractions(mockMovieRepository);
  });
}