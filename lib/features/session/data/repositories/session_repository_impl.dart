import 'package:magic_fit/features/session/data/database/database_helper.dart';
import 'package:magic_fit/features/session/data/models/session_model.dart';
import 'package:magic_fit/features/session/data/models/set_model.dart';
import 'package:magic_fit/features/session/domain/entities/exercise_set.dart';
import 'package:magic_fit/features/session/domain/entities/training_session.dart';
import 'package:magic_fit/features/session/domain/repositories/session_repository.dart';
import 'package:sqflite/sqflite.dart';

class SessionRepositoryImpl implements SessionRepository {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  @override
  Future<List<TrainingSession>> getAllSessions() async {
    final db = await _databaseHelper.database;

    final sessionMaps = await db.query('sessions', orderBy: 'date DESC');
    final sessions = <TrainingSession>[];

    for (final sessionMap in sessionMaps) {
      final sessionModel = SessionModel.fromMap(sessionMap);

      final setMaps = await db.query(
        'sets',
        where: 'session_id = ?',
        whereArgs: [sessionModel.id],
      );

      final sets = setMaps
          .map((map) => SetModel.fromMap(map))
          .map(
            (model) => ExerciseSet(
              id: model.id,
              exercise: model.exercise,
              weight: model.weight,
              repetitions: model.repetitions,
            ),
          )
          .toList();

      sessions.add(
        TrainingSession(
          id: sessionModel.id,
          date: DateTime.parse(sessionModel.date),
          sets: sets,
          notes: sessionModel.notes,
        ),
      );
    }

    return sessions;
  }

  @override
  Future<TrainingSession?> getSessionById(String id) async {
    final db = await _databaseHelper.database;

    final sessionMaps = await db.query(
      'sessions',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (sessionMaps.isEmpty) return null;

    final sessionModel = SessionModel.fromMap(sessionMaps.first);

    final setMaps = await db.query(
      'sets',
      where: 'session_id = ?',
      whereArgs: [id],
    );

    final sets = setMaps
        .map((map) => SetModel.fromMap(map))
        .map(
          (model) => ExerciseSet(
            id: model.id,
            exercise: model.exercise,
            weight: model.weight,
            repetitions: model.repetitions,
          ),
        )
        .toList();

    return TrainingSession(
      id: sessionModel.id,
      date: DateTime.parse(sessionModel.date),
      sets: sets,
      notes: sessionModel.notes,
    );
  }

  @override
  Future<void> saveSession(TrainingSession session) async {
    final db = await _databaseHelper.database;

    await db.transaction((txn) async {
      await txn.insert(
        'sessions',
        SessionModel(
          id: session.id,
          date: session.date.toIso8601String(),
          notes: session.notes,
        ).toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      for (final set in session.sets) {
        await txn.insert(
          'sets',
          SetModel(
            id: set.id,
            sessionId: session.id,
            exercise: set.exercise,
            weight: set.weight,
            repetitions: set.repetitions,
          ).toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  @override
  Future<void> updateSession(TrainingSession session) async {
    final db = await _databaseHelper.database;

    await db.transaction((txn) async {
      await txn.update(
        'sessions',
        SessionModel(
          id: session.id,
          date: session.date.toIso8601String(),
          notes: session.notes,
        ).toMap(),
        where: 'id = ?',
        whereArgs: [session.id],
      );

      await txn.delete(
        'sets',
        where: 'session_id = ?',
        whereArgs: [session.id],
      );

      for (final set in session.sets) {
        await txn.insert(
          'sets',
          SetModel(
            id: set.id,
            sessionId: session.id,
            exercise: set.exercise,
            weight: set.weight,
            repetitions: set.repetitions,
          ).toMap(),
        );
      }
    });
  }

  @override
  Future<void> deleteSession(String id) async {
    final db = await _databaseHelper.database;
    await db.delete('sessions', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<void> clearAllData() async {
    final db = await _databaseHelper.database;
    await db.transaction((txn) async {
      await txn.delete('sets');
      await txn.delete('sessions');
    });
  }
}
