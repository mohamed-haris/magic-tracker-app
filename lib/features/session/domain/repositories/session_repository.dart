import 'package:magic_fit/features/session/domain/entities/training_session.dart';

abstract class SessionRepository {
  Future<List<TrainingSession>> getAllSessions();
  Future<TrainingSession?> getSessionById(String id);
  Future<void> saveSession(TrainingSession session);
  Future<void> updateSession(TrainingSession session);
  Future<void> deleteSession(String id);
  Future<void> clearAllData();
}
