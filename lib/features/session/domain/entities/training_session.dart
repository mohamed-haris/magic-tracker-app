import 'exercise_set.dart';

class TrainingSession {
  final String id;
  final DateTime date;
  final List<ExerciseSet> sets;
  final String? notes;

  TrainingSession({
    required this.id,
    required this.date,
    required this.sets,
    this.notes,
  });

  int get totalSets => sets.length;
  int get totalReps => sets.fold(0, (sum, set) => sum + set.repetitions);
  double get totalVolume => sets.fold(0.0, (sum, set) => sum + set.volume);

  List<String> get uniqueExercises {
    return sets.map((set) => set.exercise).toSet().toList();
  }

  TrainingSession copyWith({
    String? id,
    DateTime? date,
    List<ExerciseSet>? sets,
    String? notes,
  }) {
    return TrainingSession(
      id: id ?? this.id,
      date: date ?? this.date,
      sets: sets ?? this.sets,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toMap() {
    return {'id': id, 'date': date.toIso8601String(), 'notes': notes};
  }

  factory TrainingSession.fromMap(Map<String, dynamic> map) {
    return TrainingSession(
      id: map['id'],
      date: DateTime.parse(map['date']),
      sets: [],
      notes: map['notes'],
    );
  }
}
