import '../models/user.dart';

/// Authentication and current-user session contract.
abstract class AuthService {
  /// Emits the signed-in user, or `null` when logged out.
  Stream<User?> watchCurrentUser();

  User? get currentUser;

  Future<User> signIn({
    required String email,
    required String password,
  });

  Future<User> signUp({
    required String email,
    required String password,
    required String name,
    required UserRole role,
  });

  Future<void> signOut();

  Future<void> updateProfile(User user);

  Future<void> assignTrainer({
    required String memberId,
    required String trainerId,
  });
}
