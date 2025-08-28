import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:magic_fit/core/theme/app_theme.dart';
import 'package:magic_fit/features/session/domain/entities/exercise_set.dart';
import 'package:magic_fit/features/session/domain/entities/training_session.dart';
import 'package:magic_fit/features/session/presentation/widgets/session_card.dart';

void main() {
  group('SessionCard Widget', () {
    final testSession = TrainingSession(
      id: '1',
      date: DateTime(2024, 1, 15, 10, 30),
      sets: [
        ExerciseSet(
          id: '1',
          exercise: 'Bench press',
          weight: 80.0,
          repetitions: 10,
        ),
      ],
    );

    testWidgets('should render without errors', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: SessionCard(
              sessions: [testSession],
              onTap: (sessionId) {},
              onDelete: (sessionId) {},
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(SessionCard), findsOneWidget);
    });
  });
}
