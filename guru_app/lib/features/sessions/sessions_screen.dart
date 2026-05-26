import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shared/shared.dart';

import '../../core/constants.dart';
import 'sessions_provider.dart';

class SessionsScreen extends ConsumerWidget {
  const SessionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(sessionFilterProvider);
    final sessionsAsync = ref.watch(sessionsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Sessions')),
      body: sessionsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorStateWidget(message: e.toString()),
        data: (_) {
          final notifier = ref.read(sessionsProvider.notifier);
          final sessions = notifier.filtered(filter);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Wrap(
                  spacing: 8,
                  children: [
                    _FilterChip(
                      label: 'All',
                      selected: filter == SessionFilter.all,
                      onTap: () => ref
                          .read(sessionFilterProvider.notifier)
                          .state = SessionFilter.all,
                    ),
                    _FilterChip(
                      label: '7 days',
                      selected: filter == SessionFilter.last7Days,
                      onTap: () => ref
                          .read(sessionFilterProvider.notifier)
                          .state = SessionFilter.last7Days,
                    ),
                    _FilterChip(
                      label: 'Month',
                      selected: filter == SessionFilter.month,
                      onTap: () => ref
                          .read(sessionFilterProvider.notifier)
                          .state = SessionFilter.month,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: sessions.isEmpty
                    ? const EmptyStateWidget(
                        title: 'No sessions in this range',
                        subtitle: 'Complete a call to see history here.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: sessions.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final log = sessions[index];
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor:
                                    kGuruPrimary.withValues(alpha: 0.12),
                                child: const Icon(
                                  Icons.play_circle_outline,
                                  color: kGuruPrimary,
                                ),
                              ),
                              title: Text(
                                DateFormat('EEE, MMM d · HH:mm')
                                    .format(log.startedAt),
                                style: AppTextStyles.body.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                '${log.durationSec ~/ 60} min'
                                '${log.rating != null ? ' · ★ ${log.rating}' : ''}',
                                style: AppTextStyles.bodySmall,
                              ),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () =>
                                  _showDetailModal(context, log),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showDetailModal(BuildContext context, SessionLog log) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Session detail', style: AppTextStyles.h2),
              const SizedBox(height: 16),
              _DetailRow(
                label: 'Started',
                value: DateFormat.yMMMd().add_Hm().format(log.startedAt),
              ),
              _DetailRow(
                label: 'Ended',
                value: DateFormat.yMMMd().add_Hm().format(log.endedAt),
              ),
              _DetailRow(
                label: 'Duration',
                value: '${log.durationSec ~/ 60} minutes',
              ),
              if (log.rating != null)
                _DetailRow(label: 'Rating', value: '★ ${log.rating}'),
              if (log.trainerNotes != null) ...[
                const SizedBox(height: 12),
                const Text('Trainer notes', style: AppTextStyles.bodySmall),
                Text(log.trainerNotes!, style: AppTextStyles.body),
              ],
              if (log.memberNotes != null) ...[
                const SizedBox(height: 12),
                const Text('Your notes', style: AppTextStyles.bodySmall),
                Text(log.memberNotes!, style: AppTextStyles.body),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: kGuruPrimary.withValues(alpha: 0.15),
      checkmarkColor: kGuruPrimary,
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: AppTextStyles.bodySmall),
          ),
          Expanded(child: Text(value, style: AppTextStyles.body)),
        ],
      ),
    );
  }
}
