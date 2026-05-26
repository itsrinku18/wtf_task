import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared/shared.dart';

import '../../core/constants.dart';
import 'members_seed.dart';

class MembersListScreen extends ConsumerWidget {
  const MembersListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Members')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: seededMembers.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final member = seededMembers[index];
          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: kTrainerPrimary.withValues(alpha: 0.12),
                child: Text(
                  member.initials,
                  style: const TextStyle(
                    color: kTrainerPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              title: Text(
                member.name,
                style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                member.isAssigned ? 'Assigned to you' : 'Unassigned',
                style: AppTextStyles.bodySmall.copyWith(
                  color: member.isAssigned
                      ? AppColors.success
                      : AppColors.grey500,
                ),
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push('/chat/${member.id}'),
            ),
          );
        },
      ),
    );
  }
}
