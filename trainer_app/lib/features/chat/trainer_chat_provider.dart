import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';
import 'package:uuid/uuid.dart';

import '../../core/hive_boxes.dart';

final trainerUnreadChatCountProvider = Provider<int>((ref) {
  ref.watch(trainerChatProvider);
  final repo = ref.read(trainerChatRepositoryProvider);
  return repo.unreadCount;
});

final trainerChatRepositoryProvider = Provider<TrainerChatRepository>((ref) {
  return TrainerChatRepository();
});

final trainerChatProvider =
    AsyncNotifierProvider<TrainerChatNotifier, void>(TrainerChatNotifier.new);

class TrainerChatNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> injectSystemMessage({
    required String memberId,
    required String text,
  }) async {
    await ref.read(trainerChatRepositoryProvider).injectSystemMessage(
          memberId: memberId,
          text: text,
        );
    ref.invalidate(trainerChatProvider);
    ref.invalidate(trainerUnreadChatCountProvider);
  }
}

class TrainerChatRepository {
  final _uuid = const Uuid();
  int unreadCount = 1;

  String _chatKey(String memberId) => 'chat_$memberId';

  Future<List<Message>> getMessages(String memberId) async {
    final box = await openChatBox();
    final list = box.get(_chatKey(memberId));
    if (list is List) {
      return list.cast<Message>();
    }
    return _seedMessages(memberId);
  }

  List<Message> _seedMessages(String memberId) {
    final now = DateTime.now();
    return [
      Message(
        id: 'seed-1',
        chatId: memberId,
        senderId: memberId,
        receiverId: 't1',
        text: 'Hey coach, can we schedule a session?',
        createdAt: now.subtract(const Duration(hours: 2)),
        status: MessageStatus.read,
      ),
    ];
  }

  Future<void> injectSystemMessage({
    required String memberId,
    required String text,
  }) async {
    final box = await openChatBox();
    final existing = await getMessages(memberId);
    final message = Message(
      id: _uuid.v4(),
      chatId: memberId,
      senderId: 'system',
      receiverId: memberId,
      text: text,
      createdAt: DateTime.now(),
      status: MessageStatus.sent,
    );
    final updated = [...existing, message];
    await box.put(_chatKey(memberId), updated);
    unreadCount++;
  }
}
