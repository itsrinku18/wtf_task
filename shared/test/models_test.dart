import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  group('User', () {
    test('serializes to and from JSON', () {
      final user = User(
        id: 'u1',
        role: UserRole.trainer,
        name: 'Alex',
        email: 'alex@example.com',
        avatarUrl: 'https://cdn.example/a.png',
        assignedTrainerId: null,
      );

      final restored = User.fromJson(user.toJson());
      expect(restored, user);
    });

    test('copyWith clears optional fields', () {
      const user = User(
        id: 'u1',
        role: UserRole.member,
        name: 'Sam',
        email: 'sam@example.com',
        avatarUrl: 'https://cdn.example/s.png',
        assignedTrainerId: 't1',
      );

      final cleared = user.copyWith(avatarUrl: null, assignedTrainerId: null);
      expect(cleared.avatarUrl, isNull);
      expect(cleared.assignedTrainerId, isNull);
    });
  });

  group('Message', () {
    test('serializes to and from JSON', () {
      final message = Message(
        id: 'm1',
        chatId: 'c1',
        senderId: 'u1',
        receiverId: 'u2',
        text: 'Hello',
        createdAt: DateTime.utc(2026, 5, 26, 12),
        status: MessageStatus.sent,
      );

      final json = message.toJson();
      expect(json['createdAt'], message.createdAt.toIso8601String());

      final restored = Message.fromJson(json);
      expect(restored, message);
    });
  });

  group('CallRequest', () {
    test('serializes status enum', () {
      final request = CallRequest(
        id: 'cr1',
        memberId: 'm1',
        trainerId: 't1',
        requestedAt: DateTime.utc(2026, 5, 26, 10),
        scheduledFor: DateTime.utc(2026, 5, 27, 10),
        note: 'Form check',
        status: CallRequestStatus.pending,
      );

      expect(CallRequest.fromJson(request.toJson()).status,
          CallRequestStatus.pending);
    });
  });

  group('SessionLog', () {
    test('copyWith updates rating', () {
      final log = SessionLog(
        id: 's1',
        memberId: 'm1',
        trainerId: 't1',
        startedAt: DateTime.utc(2026, 5, 26, 9),
        endedAt: DateTime.utc(2026, 5, 26, 10),
        durationSec: 3600,
        rating: 5,
      );

      expect(log.copyWith(rating: 4).rating, 4);
    });
  });

  group('RoomMeta', () {
    test('round-trips JSON', () {
      const meta = RoomMeta(
        id: 'r1',
        callRequestId: 'cr1',
        hmsRoomId: 'room-abc',
        hmsRoleMember: 'member',
        hmsRoleTrainer: 'trainer',
      );

      expect(RoomMeta.fromJson(meta.toJson()), meta);
    });
  });
}
