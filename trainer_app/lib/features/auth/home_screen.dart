import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared/shared.dart';

import '../../core/call_args.dart';
import '../../core/constants.dart';
import '../chat/trainer_chat_provider.dart';
import '../requests/requests_provider.dart';
import 'auth_provider.dart';

class TrainerHomeScreen extends ConsumerWidget {
  const TrainerHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(trainerAuthProvider).value?.user;
    final name = user?.name ?? 'Trainer';
    final pendingCount = ref.watch(trainerPendingCountProvider);
    final unreadChats = ref.watch(trainerUnreadChatCountProvider);

    return Scaffold(
      appBar: AppBar(
        title: RoleBadge(role: UserRole.trainer, name: name.split(' ').first),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () async {
              await ref.read(trainerAuthProvider.notifier).signOut();
              if (context.mounted) context.go('/login');
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: GridView.count(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          children: [
            _HomeTile(
              icon: Icons.people_rounded,
              label: 'Members',
              onTap: () => context.push('/members'),
            ),
            _HomeTile(
              icon: Icons.chat_bubble_rounded,
              label: 'Chats',
              badge: unreadChats > 0 ? '$unreadChats' : null,
              onTap: () => context.push('/members'),
            ),
            _HomeTile(
              icon: Icons.event_available_rounded,
              label: 'Requests',
              badge: pendingCount > 0 ? '$pendingCount' : null,
              onTap: () => context.push('/requests'),
            ),
            _HomeTile(
              icon: Icons.history_rounded,
              label: 'Sessions',
              onTap: () => context.push('/sessions'),
            ),
            _HomeTile(
              icon: Icons.video_call_rounded,
              label: 'Join call',
              onTap: () => context.push('/prejoin', extra: trainerCallArgs()),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showQuickActions(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showQuickActions(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.people_rounded, color: kTrainerPrimary),
                title: const Text('View members'),
                onTap: () {
                  Navigator.pop(context);
                  context.push('/members');
                },
              ),
              ListTile(
                leading:
                    const Icon(Icons.event_available_rounded, color: kTrainerPrimary),
                title: const Text('Review requests'),
                onTap: () {
                  Navigator.pop(context);
                  context.push('/requests');
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HomeTile extends StatelessWidget {
  const _HomeTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: kTrainerPrimary.withValues(alpha: 0.12),
                    child: Icon(icon, color: kTrainerPrimary, size: 28),
                  ),
                  if (badge != null)
                    Positioned(
                      right: -4,
                      top: -4,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: kTrainerPrimary,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          badge!,
                          style: AppTextStyles.caption.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                label,
                style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
