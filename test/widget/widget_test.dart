import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moviedb_app/domain/entities/movie.dart';
import 'package:moviedb_app/presentation/widgets/animated_widgets.dart';

void main() {
  // Sample Movie Data
  const tMovie = Movie(
    id: 123,
    title: 'Super Flutter Movie',
    overview: 'An amazing movie about widgets.',
    posterPath: '/path.jpg',
    releaseDate: '2025-01-01',
    voteAverage: 9.5,
  );

  testWidgets('MovieCard renders title, overview and rating correctly', (WidgetTester tester) async {

    bool wasTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MovieCard(
            movie: tMovie,
            onTap: () {
              wasTapped = true;
            },
          ),
        ),
      ),
    );

    // 1. Verify Title is displayed
    expect(find.text('Super Flutter Movie'), findsOneWidget);

    // 2. Verify Overview is displayed
    expect(find.text('An amazing movie about widgets.'), findsOneWidget);

    // 3. Verify Rating is displayed
    expect(find.text('9.5'), findsOneWidget);

    // 4. Verify Tap interaction
    await tester.tap(find.byType(MovieCard));
    await tester.pump(); // Rebuild after tap

    expect(wasTapped, isTrue);
  });
}