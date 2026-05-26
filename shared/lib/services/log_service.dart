import '../models/session_log.dart';

/// Session history and post-call notes contract.
abstract class LogService {
  Stream<List<SessionLog>> watchLogsForMember(String memberId);

  Stream<List<SessionLog>> watchLogsForTrainer(String trainerId);

  Future<SessionLog> startSession({
    required String memberId,
    required String trainerId,
  });

  Future<SessionLog> endSession({
    required String sessionId,
    int? rating,
    String? trainerNotes,
    String? memberNotes,
  });

  Future<SessionLog?> getSession(String sessionId);

  Future<List<SessionLog>> getHistory({
    required String userId,
    DateTime? from,
    DateTime? to,
  });
}
