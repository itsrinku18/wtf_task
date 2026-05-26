import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared/shared.dart';

import '../../core/call_args.dart';
import '../../core/constants.dart';
import 'auth_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider).value;
    final name = auth?.user?.name ?? 'Member';

    return Scaffold(
      appBar: AppBar(
        title: Text('Hi, $name'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () async {
              await ref.read(authProvider.notifier).signOut();
              if (context.mounted) context.go('/onboarding');
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          const Text('What would you like to do?', style: AppTextStyles.h2),
          const SizedBox(height: 20),
          _HomeCard(
            icon: Icons.chat_bubble_rounded,
            title: 'Chat',
            subtitle: 'Message your trainer',
            color: kGuruPrimary,
            onTap: () => context.push('/chat'),
          ),
          const SizedBox(height: 12),
          _HomeCard(
            icon: Icons.calendar_month_rounded,
            title: 'Schedule',
            subtitle: 'Book a live session',
            color: AppColors.warning,
            onTap: () => context.push('/schedule'),
          ),
          const SizedBox(height: 12),
          _HomeCard(
            icon: Icons.history_rounded,
            title: 'Sessions',
            subtitle: 'Review past workouts',
            color: AppColors.success,
            onTap: () => context.push('/sessions'),
          ),
          const SizedBox(height: 12),
          _HomeCard(
            icon: Icons.video_call_rounded,
            title: 'Join call',
            subtitle: 'Live session with trainer',
            color: kGuruPrimary,
            onTap: () => context.push('/prejoin', extra: guruCallArgs()),
          ),
        ],
        ),
      ),
    );
  }
}

class _HomeCard extends StatelessWidget {
  const _HomeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: color.withValues(alpha: 0.12),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTextStyles.h2),
                    const SizedBox(height: 4),
                    Text(subtitle, style: AppTextStyles.bodySmall),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.grey400),
            ],
          ),
        ),
      ),
    );
  }
}
