import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  group('SessionLog duration', () {
    test('durationSec matches endedAt.difference(startedAt).inSeconds', () {
      final startedAt = DateTime.utc(2026, 5, 26, 9, 0, 0);
      final endedAt = DateTime.utc(2026, 5, 26, 10, 30, 45);
      final expectedDuration = endedAt.difference(startedAt).inSeconds;

      final log = SessionLog(
        id: 'session-1',
        memberId: 'member-dk',
        trainerId: 't1',
        startedAt: startedAt,
        endedAt: endedAt,
        durationSec: expectedDuration,
        rating: 5,
        trainerNotes: 'Good form',
        memberNotes: 'Felt strong',
      );

      expect(log.durationSec, expectedDuration);
      expect(endedAt.difference(startedAt).inSeconds, 5445);
      expect(log.durationSec, 5445);
    });
  });
}
