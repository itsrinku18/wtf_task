import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';

import '../../core/constants.dart';
import 'chat_notifier.dart';

class ConversationScreen extends ConsumerStatefulWidget {
  const ConversationScreen({super.key, required this.chatId});

  final String chatId;

  @override
  ConsumerState<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends ConsumerState<ConversationScreen> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();

  static const _quickReplies = [
    'Got it 👍',
    'Can we talk at 6?',
    'Share plan?',
  ];

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: AppMotion.normal,
        curve: AppMotion.curve,
      );
    });
  }

  Future<void> _send(String text) async {
    await ref
        .read(conversationProvider(widget.chatId).notifier)
        .sendMessage(text);
    _inputController.clear();
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final messagesAsync = ref.watch(conversationProvider(widget.chatId));
    final isTyping = ref.watch(trainerTypingProvider(widget.chatId));
    final notifier =
        ref.read(conversationProvider(widget.chatId).notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Aarav Sharma'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: RoleBadge(role: UserRole.trainer, name: 'Aarav'),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: messagesAsync.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (e, _) => ErrorStateWidget(message: e.toString()),
              data: (_) {
                return StreamBuilder<List<Message>>(
                  stream: notifier.watchMessages(),
                  initialData: messagesAsync.value ?? [],
                  builder: (context, snapshot) {
                    final messages = snapshot.data ?? [];
                    if (messages.isNotEmpty) _scrollToBottom();

                    return ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      itemCount: messages.length + (isTyping ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (isTyping && index == messages.length) {
                          return const _TypingIndicator();
                        }
                        final msg = messages[index];
                        final isMember =
                            msg.senderId == ConversationNotifier.memberId;
                        return _MessageBubble(
                          message: msg,
                          isMember: isMember,
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
          _QuickReplyChips(
            replies: _quickReplies,
            onSelected: _send,
          ),
          _MessageInputBar(
            controller: _inputController,
            onSend: () => _send(_inputController.text),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.message,
    required this.isMember,
  });

  final Message message;
  final bool isMember;

  @override
  Widget build(BuildContext context) {
    final bg = isMember ? kGuruPrimary : AppColors.trainerPrimary;
    final align = isMember ? CrossAxisAlignment.end : CrossAxisAlignment.start;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: align,
        children: [
          Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * 0.78,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: Radius.circular(isMember ? 16 : 4),
                bottomRight: Radius.circular(isMember ? 4 : 16),
              ),
            ),
            child: Text(
              message.text,
              style: AppTextStyles.body.copyWith(color: Colors.white),
            ),
          ),
          const SizedBox(height: 4),
          _MessageStatusTicks(status: message.status, isMember: isMember),
        ],
      ),
    );
  }
}

class _MessageStatusTicks extends StatelessWidget {
  const _MessageStatusTicks({
    required this.status,
    required this.isMember,
  });

  final MessageStatus status;
  final bool isMember;

  @override
  Widget build(BuildContext context) {
    if (!isMember) return const SizedBox.shrink();

    final color = status == MessageStatus.read
        ? kGuruPrimary
        : AppColors.grey400;

    if (status == MessageStatus.sending) {
      return Icon(Icons.access_time, size: 14, color: color);
    }

    if (status == MessageStatus.sent) {
      return Icon(Icons.check, size: 16, color: color);
    }

    return Icon(Icons.done_all, size: 16, color: color);
  }
}

class _TypingIndicator extends StatefulWidget {
  const _TypingIndicator();

  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.grey100,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            return AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                final offset = (_controller.value * 3 - i).clamp(0.0, 1.0);
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppColors.grey500
                        .withValues(alpha: 0.35 + offset * 0.55),
                    shape: BoxShape.circle,
                  ),
                );
              },
            );
          }),
        ),
      ),
    );
  }
}

class _QuickReplyChips extends StatelessWidget {
  const _QuickReplyChips({
    required this.replies,
    required this.onSelected,
  });

  final List<String> replies;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Row(
        children: replies
            .map(
              (r) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ActionChip(
                  label: Text(r),
                  onPressed: () => onSelected(r),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _MessageInputBar extends StatelessWidget {
  const _MessageInputBar({
    required this.controller,
    required this.onSend,
  });

  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 8,
      color: AppColors.white,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  minLines: 1,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    hintText: 'Type a message…',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                  ),
                  onSubmitted: (_) => onSend(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: onSend,
                icon: const Icon(Icons.send_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
