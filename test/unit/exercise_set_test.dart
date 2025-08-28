import 'package:flutter_test/flutter_test.dart';
import 'package:magic_fit/features/session/domain/entities/exercise_set.dart';

void main() {
  group('ExerciseSet', () {
    test('should calculate volume correctly', () {
      final set = ExerciseSet(
        id: '1',
        exercise: 'Bench press',
        weight: 80.0,
        repetitions: 10,
      );

      expect(set.volume, 800.0);
    });

    test('should create copy with updated values', () {
      final originalSet = ExerciseSet(
        id: '1',
        exercise: 'Bench press',
        weight: 80.0,
        repetitions: 10,
      );

      final updatedSet = originalSet.copyWith(weight: 90.0);

      expect(updatedSet.weight, 90.0);
      expect(updatedSet.exercise, 'Bench press');
      expect(updatedSet.repetitions, 10);
      expect(updatedSet.id, '1');
    });
  });
}
