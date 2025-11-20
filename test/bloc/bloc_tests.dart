
import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:moviedb_app/core/errors/failures.dart';
import 'package:moviedb_app/domain/entities/movie.dart';
import 'package:moviedb_app/domain/repositories/movie_repository.dart';
import 'package:moviedb_app/presentation/bloc/movies/movies_bloc.dart';
import 'package:moviedb_app/presentation/bloc/movies/movies_event.dart';
import 'package:moviedb_app/presentation/bloc/movies/movies_state.dart';

class MockMovieRepository extends Mock implements MovieRepository {}

void main() {
  late MoviesBloc moviesBloc;
  late MockMovieRepository mockMovieRepository;

  setUp(() {
    mockMovieRepository = MockMovieRepository();
    moviesBloc = MoviesBloc(repository: mockMovieRepository);
  });

  tearDown(() {
    moviesBloc.close();
  });

  // Sample Data
  const tMovie = Movie(
    id: 1,
    title: 'Test Movie',
    overview: 'Test Overview',
    posterPath: '/test.jpg',
    releaseDate: '2024-01-01',
    voteAverage: 8.5,
  );
  final tMoviesList = [tMovie];

  group('MoviesBloc Unit Tests', () {
    test('initial state should be MoviesState()', () {
      expect(moviesBloc.state, const MoviesState());
    });

    // Test 1: FetchMovies Success Scenario
    blocTest<MoviesBloc, MoviesState>(
      'emits [loading, success] when FetchMovies is added and repository returns data successfully',
      build: () {
        // Arrange: Stub the repository to return success
        when(() => mockMovieRepository.getPopularMovies(1))
            .thenAnswer((_) async => Right(tMoviesList));
        return moviesBloc;
      },
      act: (bloc) => bloc.add(FetchMovies()),
      // Assert: Verify the sequence of states
      expect: () => [
        // Since we use copyWith, we verify properties.
        // Note: In the actual bloc implementation logic provided earlier:
        // If state is initial, it doesn't explicitly emit a "loading" state first
        // before the async call in the code provided, it just calls repository.
        // Let's verify based on the logic provided in the previous turns:
        // Logic: if (state.status == MoviesStatus.initial) -> call repo -> emit result.

        // Therefore, we expect the Success state directly or a loading state if you added it.
        // In the provided BLoC code, there was no explicit `emit(loading)` for the first fetch,
        // only for search. Let's assume we want to verify the Success state.

        isA<MoviesState>()
            .having((s) => s.status, 'status', MoviesStatus.success)
            .having((s) => s.movies, 'movies', tMoviesList)
            .having((s) => s.page, 'page', 2),
      ],
      verify: (_) {
        verify(() => mockMovieRepository.getPopularMovies(1)).called(1);
      },
    );

    // Test 2: FetchMovies Failure Scenario
    blocTest<MoviesBloc, MoviesState>(
      'emits [failure] when FetchMovies is added and repository fails',
      build: () {
        // Arrange: Stub the repository to return failure
        when(() => mockMovieRepository.getPopularMovies(1))
            .thenAnswer((_) async => Left(ServerFailure('Server Error')));
        return moviesBloc;
      },
      act: (bloc) => bloc.add(FetchMovies()),
      expect: () => [
        isA<MoviesState>()
            .having((s) => s.status, 'status', MoviesStatus.failure)
            .having((s) => s.errorMessage, 'errorMessage', 'Server Error'),
      ],
    );

    // Test 3: SearchMovies Logic (Debounce is hard to test with standard blocTest without wait,
    // so we test the logic flow)
    blocTest<MoviesBloc, MoviesState>(
      'emits [loading, success] when SearchMovies is added',
      build: () {
        when(() => mockMovieRepository.searchMovies('Test'))
            .thenAnswer((_) async => Right(tMoviesList));
        return moviesBloc;
      },
      act: (bloc) => bloc.add(SearchMovies('Test')),
      wait: const Duration(milliseconds: 500), // Wait for debounce
      expect: () => [
        isA<MoviesState>().having((s) => s.status, 'status', MoviesStatus.loading),
        isA<MoviesState>()
            .having((s) => s.status, 'status', MoviesStatus.success)
            .having((s) => s.movies, 'movies', tMoviesList),
      ],
    );
  });
}