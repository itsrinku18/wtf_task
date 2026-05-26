import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';

import 'auth_repository.dart';
import 'auth_state.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

final authProvider =
    AsyncNotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);

class AuthNotifier extends AsyncNotifier<AuthState> {
  @override
  Future<AuthState> build() async {
    return ref.read(authRepositoryProvider).load();
  }

  Future<void> completeOnboarding() async {
    await ref.read(authRepositoryProvider).completeOnboarding();
    state = AsyncData(
      (state.value ?? const AuthState()).copyWith(onboardingComplete: true),
    );
  }

  Future<User> saveProfile({
    required String name,
    required String trainerId,
    required String trainerName,
  }) async {
    final user = await ref.read(authRepositoryProvider).saveProfile(
          name: name,
          trainerId: trainerId,
          trainerName: trainerName,
        );
    state = AsyncData(
      AuthState(
        onboardingComplete: true,
        profileComplete: true,
        user: user,
      ),
    );
    return user;
  }

  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).signOut();
    state = const AsyncData(AuthState());
  }
}
