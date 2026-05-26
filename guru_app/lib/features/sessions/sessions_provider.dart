import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';

enum SessionFilter { all, last7Days, month }

final sessionFilterProvider =
    StateProvider<SessionFilter>((ref) => SessionFilter.all);

final sessionsProvider =
    AsyncNotifierProvider<SessionsNotifier, List<SessionLog>>(
  SessionsNotifier.new,
);

class SessionsNotifier extends AsyncNotifier<List<SessionLog>> {
  @override
  Future<List<SessionLog>> build() async {
    final box = await openSessionsBox();
    final stored = box.values.whereType<SessionLog>().toList();
    if (stored.isNotEmpty) return stored;
    return _seed();
  }

  List<SessionLog> _seed() {
    final now = DateTime.now();
    return [
      SessionLog(
        id: 's1',
        memberId: 'member-dk',
        trainerId: 't1',
        startedAt: now.subtract(const Duration(days: 1, hours: 1)),
        endedAt: now.subtract(const Duration(days: 1)),
        durationSec: 3600,
        rating: 5,
        trainerNotes: 'Solid squat depth.',
        memberNotes: 'Felt strong.',
      ),
      SessionLog(
        id: 's2',
        memberId: 'member-dk',
        trainerId: 't1',
        startedAt: now.subtract(const Duration(days: 8, hours: 1)),
        endedAt: now.subtract(const Duration(days: 8)),
        durationSec: 2700,
        rating: 4,
        trainerNotes: 'Work on tempo.',
      ),
      SessionLog(
        id: 's3',
        memberId: 'member-dk',
        trainerId: 't1',
        startedAt: now.subtract(const Duration(days: 35, hours: 1)),
        endedAt: now.subtract(const Duration(days: 35)),
        durationSec: 3000,
        rating: 5,
      ),
    ];
  }

  List<SessionLog> filtered(SessionFilter filter) {
    final all = [...?state.value]
      ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
    final now = DateTime.now();
    return switch (filter) {
      SessionFilter.all => all,
      SessionFilter.last7Days => all
          .where((s) => now.difference(s.startedAt).inDays <= 7)
          .toList(),
      SessionFilter.month => all
          .where(
            (s) =>
                s.startedAt.year == now.year &&
                s.startedAt.month == now.month,
          )
          .toList(),
    };
  }
}
