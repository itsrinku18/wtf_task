import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared/shared.dart';

import '../../core/constants.dart';
import 'chat_models.dart';
import 'chat_notifier.dart';

class ChatListScreen extends ConsumerWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final threadsAsync = ref.watch(chatNotifierProvider);
    final notifier = ref.read(chatNotifierProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Chat')),
      body: threadsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorStateWidget(
          message: e.toString(),
          onRetry: () => ref.invalidate(chatNotifierProvider),
        ),
        data: (threads) {
          if (threads.isEmpty) {
            return EmptyStateWidget(
              title: 'No conversations yet',
              subtitle: 'Start chatting with your trainer.',
              actionLabel: 'New chat',
              onAction: () => _openNewChat(context),
            );
          }
          return StreamBuilder<List<ChatThread>>(
            stream: notifier.threadStream,
            initialData: threads,
            builder: (context, snapshot) {
              final list = snapshot.data ?? threads;
              return ListView.separated(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: list.length,
                separatorBuilder: (_, __) => const Divider(height: 1, indent: 72),
                itemBuilder: (context, index) {
                  final thread = list[index];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: kGuruPrimary.withValues(alpha: 0.12),
                      child: Text(
                        thread.trainerName.characters.first,
                        style: const TextStyle(
                          color: kGuruPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    title: Text(thread.trainerName, style: AppTextStyles.body),
                    subtitle: Text(
                      thread.lastMessage,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall,
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(thread.relativeTime, style: AppTextStyles.caption),
                        if (thread.unreadCount > 0) ...[
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: kGuruPrimary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${thread.unreadCount}',
                              style: AppTextStyles.caption.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    onTap: () {
                      ref
                          .read(chatNotifierProvider.notifier)
                          .markThreadRead(thread.id);
                      context.push('/chat/${thread.id}');
                    },
                  );
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openNewChat(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _openNewChat(BuildContext context) {
    context.push('/chat/chat-trainer');
  }
}
