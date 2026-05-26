import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';

import '../../core/constants.dart';
import '../members/members_seed.dart';
import 'trainer_chat_provider.dart';

class TrainerChatScreen extends ConsumerWidget {
  const TrainerChatScreen({super.key, required this.memberId});

  final String memberId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(trainerChatProvider);
    final repo = ref.read(trainerChatRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(memberNameById(memberId)),
      ),
      body: FutureBuilder<List<Message>>(
        future: repo.getMessages(memberId),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final messages = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: messages.length,
            itemBuilder: (context, index) {
              final msg = messages[index];
              final isSystem = msg.senderId == 'system';
              final isTrainer = msg.senderId == 't1';
              final bg = isSystem
                  ? AppColors.grey100
                  : isTrainer
                      ? kTrainerPrimary
                      : AppColors.guruPrimary;
              return Align(
                alignment: isTrainer || isSystem
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.sizeOf(context).width * 0.85,
                  ),
                  decoration: BoxDecoration(
                    color: isSystem ? bg : bg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    msg.text,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: isSystem ? AppColors.grey800 : Colors.white,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
