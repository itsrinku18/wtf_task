import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared/shared.dart';

import '../../core/constants.dart';
import 'auth_provider.dart';
import 'auth_repository.dart';

class TrainerLoginScreen extends ConsumerWidget {
  const TrainerLoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(trainerAuthProvider);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              const Icon(
                Icons.sports_gymnastics_rounded,
                size: 72,
                color: kTrainerPrimary,
              ),
              const SizedBox(height: 24),
              const Text(
                'Trainer Portal',
                style: AppTextStyles.h1,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Manage members, approve calls, and run live sessions.',
                style: AppTextStyles.body,
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              auth.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Text('Error: $e'),
                data: (_) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          await ref
                              .read(trainerAuthProvider.notifier)
                              .loginAsAarav();
                          if (context.mounted) context.go('/home');
                        },
                        icon: const Icon(Icons.login_rounded),
                        label: const Text('Login as Aarav'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Prefills: ${TrainerAuthRepository.seededTrainer.name} '
                      '(id: ${TrainerAuthRepository.seededTrainer.id})',
                      style: AppTextStyles.caption,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
