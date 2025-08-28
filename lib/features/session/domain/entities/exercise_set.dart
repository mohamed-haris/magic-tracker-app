class ExerciseSet {
  final String id;
  final String exercise;
  final double weight;
  final int repetitions;

  ExerciseSet({
    required this.id,
    required this.exercise,
    required this.weight,
    required this.repetitions,
  });

  double get volume => weight * repetitions;

  ExerciseSet copyWith({
    String? id,
    String? exercise,
    double? weight,
    int? repetitions,
  }) {
    return ExerciseSet(
      id: id ?? this.id,
      exercise: exercise ?? this.exercise,
      weight: weight ?? this.weight,
      repetitions: repetitions ?? this.repetitions,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'exercise': exercise,
      'weight': weight,
      'repetitions': repetitions,
    };
  }

  factory ExerciseSet.fromMap(Map<String, dynamic> map) {
    return ExerciseSet(
      id: map['id'],
      exercise: map['exercise'],
      weight: map['weight'],
      repetitions: map['repetitions'],
    );
  }
}
