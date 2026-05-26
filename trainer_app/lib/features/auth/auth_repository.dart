import 'package:shared/shared.dart';

import '../../core/constants.dart';
import '../../core/hive_boxes.dart';
import 'auth_state.dart';

class TrainerAuthRepository {
  static const seededTrainer = User(
    id: 't1',
    role: UserRole.trainer,
    name: 'Aarav Shah',
    email: 'aarav@example.com',
  );

  Future<TrainerAuthState> load() async {
    final box = await openAuthBox();
    final loggedIn = box.get(kAuthLoggedIn, defaultValue: false) as bool;
    final user = box.get(kAuthUser) as User?;
    if (loggedIn && user != null) {
      return TrainerAuthState(user: user);
    }
    return const TrainerAuthState();
  }

  Future<User> loginAsSeededTrainer() async {
    final box = await openAuthBox();
    await box.put(kAuthUser, seededTrainer);
    await box.put(kAuthLoggedIn, true);
    return seededTrainer;
  }

  Future<void> signOut() async {
    final box = await openAuthBox();
    await box.clear();
  }
}
