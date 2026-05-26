import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants.dart';
import 'auth_provider.dart';
import 'auth_state.dart';

class TrainerSplashScreen extends ConsumerStatefulWidget {
  const TrainerSplashScreen({super.key});

  @override
  ConsumerState<TrainerSplashScreen> createState() =>
      _TrainerSplashScreenState();
}

class _TrainerSplashScreenState extends ConsumerState<TrainerSplashScreen> {
  bool _navigated = false;

  void _go(TrainerAuthState auth) {
    if (_navigated) return;
    _navigated = true;
    if (!mounted) return;
    context.go(auth.isLoggedIn ? '/home' : '/login');
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<TrainerAuthState>>(trainerAuthProvider, (_, next) {
      next.whenData(_go);
    });
    ref.watch(trainerAuthProvider).whenData((auth) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _go(auth));
    });
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(color: kTrainerPrimary),
      ),
    );
  }
}
