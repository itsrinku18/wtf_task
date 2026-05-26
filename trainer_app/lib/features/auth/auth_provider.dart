import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';

import 'auth_repository.dart';
import 'auth_state.dart';

final trainerAuthRepositoryProvider =
    Provider<TrainerAuthRepository>((ref) => TrainerAuthRepository());

final trainerAuthProvider =
    AsyncNotifierProvider<TrainerAuthNotifier, TrainerAuthState>(
  TrainerAuthNotifier.new,
);

class TrainerAuthNotifier extends AsyncNotifier<TrainerAuthState> {
  @override
  Future<TrainerAuthState> build() async {
    return ref.read(trainerAuthRepositoryProvider).load();
  }

  Future<User> loginAsAarav() async {
    final user =
        await ref.read(trainerAuthRepositoryProvider).loginAsSeededTrainer();
    state = AsyncData(TrainerAuthState(user: user));
    return user;
  }

  Future<void> signOut() async {
    await ref.read(trainerAuthRepositoryProvider).signOut();
    state = const AsyncData(TrainerAuthState());
  }
}
