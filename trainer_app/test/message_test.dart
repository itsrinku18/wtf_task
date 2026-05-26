import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  group('Message JSON', () {
    test('fromJson(toJson()) round-trip preserves all fields', () {
      final original = Message(
        id: 'msg-1',
        chatId: 'chat-trainer',
        senderId: 'member-dk',
        receiverId: 't1',
        text: 'See you at 6?',
        createdAt: DateTime.utc(2026, 5, 26, 14, 30, 15),
        status: MessageStatus.sent,
      );

      final json = original.toJson();
      final restored = Message.fromJson(json);

      expect(restored.id, original.id);
      expect(restored.chatId, original.chatId);
      expect(restored.senderId, original.senderId);
      expect(restored.receiverId, original.receiverId);
      expect(restored.text, original.text);
      expect(restored.createdAt, original.createdAt);
      expect(restored.status, original.status);
      expect(restored, original);
    });
  });
}
