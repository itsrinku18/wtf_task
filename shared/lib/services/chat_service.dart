import '../models/message.dart';

/// Chat and messaging contract.
abstract class ChatService {
  /// Stream of messages for a chat, ordered by [Message.createdAt].
  Stream<List<Message>> watchMessages(String chatId);

  Future<List<Message>> getMessages(String chatId);

  Future<Message> sendMessage({
    required String chatId,
    required String senderId,
    required String receiverId,
    required String text,
  });

  Future<void> markAsRead({
    required String chatId,
    required String readerId,
  });

  Future<void> deleteMessage(String messageId);
}
