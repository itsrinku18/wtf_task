import 'package:shared/shared.dart';

/// Persisted authentication and onboarding state.
class AuthState {
  const AuthState({
    this.onboardingComplete = false,
    this.profileComplete = false,
    this.user,
  });

  final bool onboardingComplete;
  final bool profileComplete;
  final User? user;

  bool get isLoggedIn => profileComplete && user != null;

  AuthState copyWith({
    bool? onboardingComplete,
    bool? profileComplete,
    User? user,
  }) {
    return AuthState(
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
      profileComplete: profileComplete ?? this.profileComplete,
      user: user ?? this.user,
    );
  }
}
