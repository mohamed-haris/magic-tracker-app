class SessionModel {
  final String id;
  final String date;
  final String? notes;

  SessionModel({required this.id, required this.date, this.notes});

  Map<String, dynamic> toMap() {
    return {'id': id, 'date': date, 'notes': notes};
  }

  factory SessionModel.fromMap(Map<String, dynamic> map) {
    return SessionModel(id: map['id'], date: map['date'], notes: map['notes']);
  }
}
