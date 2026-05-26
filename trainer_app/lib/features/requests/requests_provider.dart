import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shared/shared.dart';
import 'package:uuid/uuid.dart';

import '../../core/hive_boxes.dart';
import '../auth/auth_repository.dart';
import '../chat/trainer_chat_provider.dart';
final trainerRequestsProvider =
    AsyncNotifierProvider<TrainerRequestsNotifier, List<CallRequest>>(
  TrainerRequestsNotifier.new,
);

final trainerPendingCountProvider = Provider<int>((ref) {
  final requests = ref.watch(trainerRequestsProvider).value ?? [];
  return requests
      .where(
        (r) =>
            r.trainerId == TrainerAuthRepository.seededTrainer.id &&
            r.status == CallRequestStatus.pending,
      )
      .length;
});

class TrainerRequestsNotifier extends AsyncNotifier<List<CallRequest>> {
  final _uuid = const Uuid();

  @override
  Future<List<CallRequest>> build() async {
    final box = await openScheduleBox();
    final stored = box.values.whereType<CallRequest>().toList();
    if (stored.isNotEmpty) {
      return stored
          .where((r) => r.trainerId == TrainerAuthRepository.seededTrainer.id)
          .toList();
    }
    return _seed();
  }

  List<CallRequest> _seed() {
    final now = DateTime.now();
    return [
      CallRequest(
        id: 'cr-t-1',
        memberId: 'member-dk',
        trainerId: 't1',
        requestedAt: now.subtract(const Duration(hours: 3)),
        scheduledFor: now.add(const Duration(days: 1, hours: 10)),
        note: 'Leg day form check',
        status: CallRequestStatus.pending,
      ),
      CallRequest(
        id: 'cr-t-2',
        memberId: 'member-riya',
        trainerId: 't1',
        requestedAt: now.subtract(const Duration(days: 1)),
        scheduledFor: now.add(const Duration(days: 2, hours: 9)),
        note: 'Upper body hypertrophy',
        status: CallRequestStatus.pending,
      ),
      CallRequest(
        id: 'cr-t-3',
        memberId: 'member-dk',
        trainerId: 't1',
        requestedAt: now.subtract(const Duration(days: 4)),
        scheduledFor: now.subtract(const Duration(days: 2)),
        note: 'Recovery mobility',
        status: CallRequestStatus.approved,
      ),
      CallRequest(
        id: 'cr-t-4',
        memberId: 'member-arjun',
        trainerId: 't1',
        requestedAt: now.subtract(const Duration(days: 6)),
        scheduledFor: now.subtract(const Duration(days: 5)),
        note: 'Nutrition check-in',
        status: CallRequestStatus.declined,
      ),
    ];
  }

  Future<void> _persistAll(List<CallRequest> allInBox) async {
    final box = await openScheduleBox();
    await box.clear();
    for (final r in allInBox) {
      await box.put(r.id, r);
    }
    state = AsyncData(
      allInBox
          .where((r) => r.trainerId == TrainerAuthRepository.seededTrainer.id)
          .toList(),
    );
  }

  Future<List<CallRequest>> _loadAllFromBox() async {
    final box = await openScheduleBox();
    final stored = box.values.whereType<CallRequest>().toList();
    return stored.isNotEmpty ? stored : _seed();
  }

  List<CallRequest> forStatus(CallRequestStatus status) {
    return (state.value ?? [])
        .where((r) => r.status == status)
        .toList()
      ..sort((a, b) => b.requestedAt.compareTo(a.requestedAt));
  }

  Future<void> approve(String requestId) async {
    final all = await _loadAllFromBox();
    final index = all.indexWhere((r) => r.id == requestId);
    if (index < 0) return;

    final request = all[index];
    final updated = request.copyWith(status: CallRequestStatus.approved);
    all[index] = updated;
    await _persistAll(all);

    final room = RoomMeta(
      id: _uuid.v4(),
      callRequestId: request.id,
      hmsRoomId: 'room-${request.id}',
      hmsRoleMember: 'member',
      hmsRoleTrainer: 'host',
    );
    final roomBox = await openRoomBox();
    await roomBox.put(request.id, room);

    final date = DateFormat('EEE, MMM d').format(request.scheduledFor);
    final time = DateFormat('HH:mm').format(request.scheduledFor);
    await ref.read(trainerChatProvider.notifier).injectSystemMessage(
          memberId: request.memberId,
          text: '✅ Call approved for $date $time',
        );
  }

  Future<void> decline(String requestId, String reason) async {
    final all = await _loadAllFromBox();
    final index = all.indexWhere((r) => r.id == requestId);
    if (index < 0) return;

    final request = all[index];
    all[index] = request.copyWith(status: CallRequestStatus.declined);
    await _persistAll(all);

    await ref.read(trainerChatProvider.notifier).injectSystemMessage(
          memberId: request.memberId,
          text: '❌ Call request declined. Reason: $reason',
        );
  }

  static String timeSince(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}
