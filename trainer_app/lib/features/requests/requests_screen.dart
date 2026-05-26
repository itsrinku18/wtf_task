import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shared/shared.dart';

import '../../core/constants.dart';
import '../members/members_seed.dart';
import 'requests_provider.dart';

class TrainerRequestsScreen extends ConsumerStatefulWidget {
  const TrainerRequestsScreen({super.key});

  @override
  ConsumerState<TrainerRequestsScreen> createState() =>
      _TrainerRequestsScreenState();
}

class _TrainerRequestsScreenState extends ConsumerState<TrainerRequestsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _declineWithReason(String requestId) async {
    final controller = TextEditingController();
    final reason = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Decline request', style: AppTextStyles.h2),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Reason',
                  hintText: 'Share why you are declining…',
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  final text = controller.text.trim();
                  if (text.isEmpty) return;
                  Navigator.pop(context, text);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                ),
                child: const Text('Decline'),
              ),
            ],
          ),
        );
      },
    );
    controller.dispose();
    if (reason == null || !mounted) return;

    await ref
        .read(trainerRequestsProvider.notifier)
        .decline(requestId, reason);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Request declined')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final requestsAsync = ref.watch(trainerRequestsProvider);
    final notifier = ref.read(trainerRequestsProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Requests'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: kTrainerPrimary,
          indicatorColor: kTrainerPrimary,
          tabs: const [
            Tab(text: 'Pending'),
            Tab(text: 'Approved'),
            Tab(text: 'Declined'),
          ],
        ),
      ),
      body: requestsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorStateWidget(message: e.toString()),
        data: (_) => TabBarView(
          controller: _tabController,
          children: [
            _RequestList(
              requests: notifier.forStatus(CallRequestStatus.pending),
              showActions: true,
              onApprove: (id) async {
                await ref.read(trainerRequestsProvider.notifier).approve(id);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Approved — room created & member notified'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              },
              onDecline: _declineWithReason,
            ),
            _RequestList(
              requests: notifier.forStatus(CallRequestStatus.approved),
            ),
            _RequestList(
              requests: notifier.forStatus(CallRequestStatus.declined),
            ),
          ],
        ),
      ),
    );
  }
}

class _RequestList extends StatelessWidget {
  const _RequestList({
    required this.requests,
    this.showActions = false,
    this.onApprove,
    this.onDecline,
  });

  final List<CallRequest> requests;
  final bool showActions;
  final Future<void> Function(String id)? onApprove;
  final Future<void> Function(String id)? onDecline;

  @override
  Widget build(BuildContext context) {
    if (requests.isEmpty) {
      return const EmptyStateWidget(
        title: 'Nothing here',
        subtitle: 'No requests in this tab.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: requests.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final r = requests[index];
        final memberName = memberNameById(r.memberId);
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        memberName,
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      TrainerRequestsNotifier.timeSince(r.requestedAt),
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(r.note, style: AppTextStyles.bodySmall),
                const SizedBox(height: 4),
                Text(
                  DateFormat('EEE, MMM d · HH:mm').format(r.scheduledFor),
                  style: AppTextStyles.caption,
                ),
                if (showActions) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => onDecline?.call(r.id),
                          child: const Text('Decline'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => onApprove?.call(r.id),
                          child: const Text('Approve'),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
