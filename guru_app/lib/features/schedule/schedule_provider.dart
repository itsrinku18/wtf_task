import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';
import 'package:uuid/uuid.dart';

import '../../core/hive_boxes.dart';
import '../auth/auth_provider.dart';

final scheduleProvider =
    AsyncNotifierProvider<ScheduleNotifier, List<CallRequest>>(
  ScheduleNotifier.new,
);

class ScheduleNotifier extends AsyncNotifier<List<CallRequest>> {
  final _uuid = const Uuid();

  @override
  Future<List<CallRequest>> build() async {
    final box = await openScheduleBox();
    final stored = box.values.whereType<CallRequest>().toList();
    if (stored.isNotEmpty) return stored;
    return _seed();
  }

  List<CallRequest> _seed() {
    final now = DateTime.now();
    return [
      CallRequest(
        id: 'cr-seed-1',
        memberId: 'member-dk',
        trainerId: 't1',
        requestedAt: now.subtract(const Duration(days: 1)),
        scheduledFor: now.add(const Duration(days: 1, hours: 10)),
        note: 'Leg day form check',
        status: CallRequestStatus.pending,
      ),
      CallRequest(
        id: 'cr-seed-2',
        memberId: 'member-dk',
        trainerId: 't1',
        requestedAt: now.subtract(const Duration(days: 3)),
        scheduledFor: now.subtract(const Duration(days: 2)),
        note: 'Upper body',
        status: CallRequestStatus.approved,
      ),
      CallRequest(
        id: 'cr-seed-3',
        memberId: 'member-dk',
        trainerId: 't1',
        requestedAt: now.subtract(const Duration(days: 5)),
        scheduledFor: now.subtract(const Duration(days: 4)),
        note: 'Recovery session',
        status: CallRequestStatus.declined,
      ),
    ];
  }

  Future<void> _persist(List<CallRequest> requests) async {
    final box = await openScheduleBox();
    await box.clear();
    for (final r in requests) {
      await box.put(r.id, r);
    }
    state = AsyncData(requests);
  }

  bool hasConflict(DateTime scheduledFor) {
    final list = state.value ?? [];
    return list.any(
      (r) =>
          r.status != CallRequestStatus.declined &&
          r.status != CallRequestStatus.cancelled &&
          r.scheduledFor.year == scheduledFor.year &&
          r.scheduledFor.month == scheduledFor.month &&
          r.scheduledFor.day == scheduledFor.day &&
          r.scheduledFor.hour == scheduledFor.hour &&
          r.scheduledFor.minute == scheduledFor.minute,
    );
  }

  Future<CallRequest> submitRequest({
    required DateTime scheduledFor,
    required String note,
  }) async {
    Validators.validateScheduleTime(scheduledFor);
    Validators.validateNote(note);

    if (hasConflict(scheduledFor)) {
      throw const ValidationException(
        'That time slot conflicts with an existing request.',
      );
    }

    final user = ref.read(authProvider).value?.user;
    final request = CallRequest(
      id: _uuid.v4(),
      memberId: user?.id ?? 'member-dk',
      trainerId: user?.assignedTrainerId ?? 't1',
      requestedAt: DateTime.now(),
      scheduledFor: scheduledFor,
      note: note.trim(),
      status: CallRequestStatus.pending,
    );

    final updated = [...?state.value, request];
    await _persist(updated);
    return request;
  }
}
