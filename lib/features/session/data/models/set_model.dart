class SetModel {
  final String id;
  final String sessionId;
  final String exercise;
  final double weight;
  final int repetitions;

  SetModel({
    required this.id,
    required this.sessionId,
    required this.exercise,
    required this.weight,
    required this.repetitions,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'session_id': sessionId,
      'exercise': exercise,
      'weight': weight,
      'repetitions': repetitions,
    };
  }

  factory SetModel.fromMap(Map<String, dynamic> map) {
    return SetModel(
      id: map['id'],
      sessionId: map['session_id'],
      exercise: map['exercise'],
      weight: map['weight'],
      repetitions: map['repetitions'],
    );
  }
}
