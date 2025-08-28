import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:magic_fit/features/session/data/repositories/session_repository_impl.dart';
import 'package:magic_fit/features/session/domain/entities/training_session.dart';
import 'package:magic_fit/features/session/domain/repositories/session_repository.dart';

final sessionRepositoryProvider = Provider<SessionRepository>((ref) {
  return SessionRepositoryImpl();
});

final sessionsProvider =
    AsyncNotifierProvider<SessionsNotifier, List<TrainingSession>>(
      () => SessionsNotifier(),
    );

class SessionsNotifier extends AsyncNotifier<List<TrainingSession>> {
  @override
  Future<List<TrainingSession>> build() async {
    final repository = ref.read(sessionRepositoryProvider);
    return repository.getAllSessions();
  }

  Future<void> addSession(TrainingSession session) async {
    state = const AsyncLoading();
    try {
      final repository = ref.read(sessionRepositoryProvider);
      await repository.saveSession(session);
      final sessions = await repository.getAllSessions();
      state = AsyncData(sessions);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
    }
  }

  Future<void> updateSession(TrainingSession session) async {
    state = const AsyncLoading();
    try {
      final repository = ref.read(sessionRepositoryProvider);
      await repository.updateSession(session);
      final sessions = await repository.getAllSessions();
      state = AsyncData(sessions);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
    }
  }

  Future<void> deleteSession(String id) async {
    try {
      final repository = ref.read(sessionRepositoryProvider);
      await repository.deleteSession(id);
      final currentSessions = state.value ?? [];
      final updatedSessions = currentSessions.where((s) => s.id != id).toList();
      state = AsyncData(updatedSessions);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
    }
  }

  Future<void> clearAllData() async {
    try {
      final repository = ref.read(sessionRepositoryProvider);
      await repository.clearAllData();
      state = const AsyncData([]);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
    }
  }
}
