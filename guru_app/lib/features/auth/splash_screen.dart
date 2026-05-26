import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants.dart';
import 'auth_provider.dart';
import 'auth_state.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  bool _navigated = false;

  void _go(AuthState auth) {
    if (_navigated) return;
    _navigated = true;
    if (!mounted) return;
    if (!auth.onboardingComplete) {
      context.go('/onboarding');
    } else if (!auth.profileComplete) {
      context.go('/profile-setup');
    } else if (auth.isLoggedIn) {
      context.go('/home');
    } else {
      context.go('/onboarding');
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<AuthState>>(authProvider, (prev, next) {
      next.whenData(_go);
    });
    ref.watch(authProvider).whenData((auth) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _go(auth));
    });
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(color: kGuruPrimary),
      ),
    );
  }
}
