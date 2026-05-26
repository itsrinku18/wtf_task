import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shared/shared.dart';

import 'schedule_provider.dart';

class MyRequestsScreen extends ConsumerWidget {
  const MyRequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestsAsync = ref.watch(scheduleProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My requests')),
      body: requestsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorStateWidget(message: e.toString()),
        data: (requests) {
          if (requests.isEmpty) {
            return const EmptyStateWidget(
              title: 'No requests yet',
              subtitle: 'Book a session from the Schedule tab.',
            );
          }

          final sorted = [...requests]
            ..sort((a, b) => b.requestedAt.compareTo(a.requestedAt));

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: sorted.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final r = sorted[index];
              return Card(
                child: ListTile(
                  title: Text(
                    DateFormat('EEE, MMM d · HH:mm').format(r.scheduledFor),
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(r.note, style: AppTextStyles.bodySmall),
                  trailing: _StatusChip(status: r.status),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final CallRequestStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      CallRequestStatus.pending => ('Pending', AppColors.warning),
      CallRequestStatus.approved => ('Approved', AppColors.success),
      CallRequestStatus.declined => ('Declined', AppColors.error),
      CallRequestStatus.cancelled => ('Cancelled', AppColors.grey500),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
