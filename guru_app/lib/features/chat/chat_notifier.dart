import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';
import 'package:uuid/uuid.dart';

import 'chat_models.dart';

final chatNotifierProvider =
    AsyncNotifierProvider<ChatNotifier, List<ChatThread>>(ChatNotifier.new);

final conversationProvider = AsyncNotifierProvider.family<ConversationNotifier,
    List<Message>, String>(ConversationNotifier.new);

/// Manages chat threads with a [StreamController] for list updates.
class ChatNotifier extends AsyncNotifier<List<ChatThread>> {
  final _updates = StreamController<List<ChatThread>>.broadcast();
  final _uuid = const Uuid();

  Stream<List<ChatThread>> get threadStream async* {
    yield await future;
    yield* _updates.stream;
  }

  @override
  Future<List<ChatThread>> build() async {
    ref.onDispose(_updates.close);
    return _seedThreads();
  }

  List<ChatThread> _seedThreads() {
    final now = DateTime.now();
    return [
      ChatThread(
        id: 'chat-trainer',
        trainerName: 'Aarav Sharma',
        lastMessage: 'Great set today — keep the tempo steady.',
        lastMessageAt: now.subtract(const Duration(minutes: 5)),
        unreadCount: 2,
      ),
      ChatThread(
        id: 'chat-support',
        trainerName: 'Guru Support',
        lastMessage: 'Your plan PDF is ready.',
        lastMessageAt: now.subtract(const Duration(hours: 2)),
        unreadCount: 0,
      ),
    ];
  }

  void _emit(List<ChatThread> threads) {
    state = AsyncData(threads);
    _updates.add(threads);
  }

  Future<void> refreshThreads() async {
    _emit(state.value ?? _seedThreads());
  }

  void markThreadRead(String chatId) {
    final threads = [...?state.value];
    final i = threads.indexWhere((t) => t.id == chatId);
    if (i < 0) return;
    threads[i] = threads[i].copyWith(unreadCount: 0);
    _emit(threads);
  }

  void onMessageSent(String chatId, String preview) {
    final threads = [...?state.value];
    final i = threads.indexWhere((t) => t.id == chatId);
    if (i < 0) return;
    threads[i] = threads[i].copyWith(
      lastMessage: preview,
      lastMessageAt: DateTime.now(),
      unreadCount: 0,
    );
    _emit(threads);
  }

  String newMessageId() => _uuid.v4();
}

/// Per-chat messages with typing simulation via stream events.
class ConversationNotifier extends FamilyAsyncNotifier<List<Message>, String> {
  final _events = StreamController<void>.broadcast();
  final _uuid = const Uuid();
  Timer? _typingTimer;

  static const memberId = 'member-dk';
  static const trainerId = 't1';

  Stream<List<Message>> watchMessages() async* {
    yield await future;
    await for (final _ in _events.stream) {
      yield state.value ?? [];
    }
  }

  @override
  Future<List<Message>> build(String chatId) async {
    ref.onDispose(() {
      _events.close();
      _typingTimer?.cancel();
    });
    return _seedMessages(chatId);
  }

  List<Message> _seedMessages(String chatId) {
    final now = DateTime.now();
    return [
      Message(
        id: 'm1',
        chatId: chatId,
        senderId: trainerId,
        receiverId: memberId,
        text: 'Hey DK — ready for leg day?',
        createdAt: now.subtract(const Duration(minutes: 12)),
        status: MessageStatus.read,
      ),
      Message(
        id: 'm2',
        chatId: chatId,
        senderId: memberId,
        receiverId: trainerId,
        text: 'Yes! Can we focus on squats?',
        createdAt: now.subtract(const Duration(minutes: 10)),
        status: MessageStatus.read,
      ),
      Message(
        id: 'm3',
        chatId: chatId,
        senderId: trainerId,
        receiverId: memberId,
        text: 'Great set today — keep the tempo steady.',
        createdAt: now.subtract(const Duration(minutes: 5)),
        status: MessageStatus.sent,
      ),
    ];
  }

  void _notify() => _events.add(null);

  Future<void> sendMessage(String text) async {
    final chatId = arg;
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final sending = Message(
      id: ref.read(chatNotifierProvider.notifier).newMessageId(),
      chatId: chatId,
      senderId: ConversationNotifier.memberId,
      receiverId: ConversationNotifier.trainerId,
      text: trimmed,
      createdAt: DateTime.now(),
      status: MessageStatus.sending,
    );

    var list = [...?state.value, sending];
    state = AsyncData(list);
    _notify();
    ref.read(chatNotifierProvider.notifier).onMessageSent(chatId, trimmed);

    await Future<void>.delayed(const Duration(milliseconds: 400));
    list = list.map((m) {
      if (m.id == sending.id) {
        return m.copyWith(status: MessageStatus.sent);
      }
      return m;
    }).toList();
    state = AsyncData(list);
    _notify();

    _simulateTrainerTyping(chatId);
  }

  void _simulateTrainerTyping(String chatId) {
    ref.read(trainerTypingProvider(chatId).notifier).state = true;
    _notify();
    _typingTimer?.cancel();
    _typingTimer = Timer(const Duration(seconds: 2), () async {
      ref.read(trainerTypingProvider(chatId).notifier).state = false;
      final reply = Message(
        id: _uuid.v4(),
        chatId: chatId,
        senderId: trainerId,
        receiverId: memberId,
        text: 'Sounds good — I will share an updated plan.',
        createdAt: DateTime.now(),
        status: MessageStatus.read,
      );
      state = AsyncData([...?state.value, reply]);
      _notify();
      ref.read(chatNotifierProvider.notifier).onMessageSent(
            chatId,
            reply.text,
          );
    });
  }
}

final trainerTypingProvider =
    StateProvider.family<bool, String>((ref, chatId) => false);
