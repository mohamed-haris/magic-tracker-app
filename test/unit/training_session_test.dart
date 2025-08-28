import 'package:flutter_test/flutter_test.dart';
import 'package:magic_fit/features/session/domain/entities/exercise_set.dart';
import 'package:magic_fit/features/session/domain/entities/training_session.dart';

void main() {
  group('TrainingSession', () {
    final testSets = [
      ExerciseSet(
        id: '1',
        exercise: 'Bench press',
        weight: 80.0,
        repetitions: 10,
      ),
      ExerciseSet(id: '2', exercise: 'Squat', weight: 100.0, repetitions: 8),
    ];

    test('should calculate total sets correctly', () {
      final session = TrainingSession(
        id: '1',
        date: DateTime.now(),
        sets: testSets,
      );

      expect(session.totalSets, 2);
    });

    test('should calculate total reps correctly', () {
      final session = TrainingSession(
        id: '1',
        date: DateTime.now(),
        sets: testSets,
      );

      expect(session.totalReps, 18);
    });

    test('should calculate total volume correctly', () {
      final session = TrainingSession(
        id: '1',
        date: DateTime.now(),
        sets: testSets,
      );

      expect(session.totalVolume, 1600.0);
    });

    test('should get unique exercises correctly', () {
      final session = TrainingSession(
        id: '1',
        date: DateTime.now(),
        sets: testSets,
      );

      final uniqueExercises = session.uniqueExercises;

      expect(uniqueExercises, contains('Bench press'));
      expect(uniqueExercises, contains('Squat'));
      expect(uniqueExercises.length, 2);
    });
  });
}
