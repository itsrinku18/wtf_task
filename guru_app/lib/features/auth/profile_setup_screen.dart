import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared/shared.dart';

import 'auth_provider.dart';
import 'trainers_seed.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _nameController = TextEditingController(text: 'DK');
  TrainerOption? _selectedTrainer;

  @override
  void initState() {
    super.initState();
    _selectedTrainer = seededTrainers.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty || _selectedTrainer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter your name and pick a trainer')),
      );
      return;
    }

    await ref.read(authProvider.notifier).saveProfile(
          name: name,
          trainerId: _selectedTrainer!.id,
          trainerName: _selectedTrainer!.name,
        );
    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Set up profile')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text('Almost there', style: AppTextStyles.h1),
          const SizedBox(height: 8),
          const Text(
            'Tell us your name and choose your trainer.',
            style: AppTextStyles.body,
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Your name',
            ),
          ),
          const SizedBox(height: 20),
          DropdownButtonFormField<TrainerOption>(
            value: _selectedTrainer,
            decoration: const InputDecoration(
              labelText: 'Assigned trainer',
            ),
            items: seededTrainers
                .map(
                  (t) => DropdownMenuItem(
                    value: t,
                    child: Text(t.name),
                  ),
                )
                .toList(),
            onChanged: (v) => setState(() => _selectedTrainer = v),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _save,
              child: const Text('Continue to Home'),
            ),
          ),
        ],
      ),
    );
  }
}
