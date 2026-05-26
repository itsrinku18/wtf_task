import 'package:shared/shared.dart';

import '../../core/constants.dart';
import '../../core/hive_boxes.dart';
import 'auth_state.dart';

class AuthRepository {
  Future<AuthState> load() async {
    final box = await openAuthBox();
    final user = box.get(kAuthUser) as User?;
    return AuthState(
      onboardingComplete: box.get(kAuthOnboardingComplete, defaultValue: false)
          as bool,
      profileComplete:
          box.get(kAuthProfileComplete, defaultValue: false) as bool,
      user: user,
    );
  }

  Future<void> completeOnboarding() async {
    final box = await openAuthBox();
    await box.put(kAuthOnboardingComplete, true);
  }

  Future<User> saveProfile({
    required String name,
    required String trainerId,
    required String trainerName,
  }) async {
    final box = await openAuthBox();
    final user = User(
      id: 'member-dk',
      role: UserRole.member,
      name: name,
      email: 'dk@example.com',
      assignedTrainerId: trainerId,
    );
    await box.put(kAuthUser, user);
    await box.put(kAuthProfileComplete, true);
    await box.put('trainer_name', trainerName);
    return user;
  }

  Future<void> signOut() async {
    final box = await openAuthBox();
    await box.clear();
  }
}
