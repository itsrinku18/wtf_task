import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_motion.dart';
import '../../utils/app_text_styles.dart';
import '../../utils/app_theme.dart';
import '../call_notifier.dart';
import '../call_route_args.dart';

class PostCallScreen extends ConsumerStatefulWidget {
  const PostCallScreen({super.key, required this.args});

  final CallRouteArgs args;

  @override
  ConsumerState<PostCallScreen> createState() => _PostCallScreenState();
}

class _PostCallScreenState extends ConsumerState<PostCallScreen> {
  int _rating = 0;
  final _notesController = TextEditingController();
  bool _saving = false;
  bool _saved = false;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final notifier = ref.read(callNotifierProvider.notifier);
    final isTrainer = widget.args.isTrainerApp;

    await notifier.saveSession(
      rating: isTrainer ? null : _rating,
      trainerNotes: isTrainer ? _notesController.text.trim() : null,
      memberNotes: isTrainer ? null : _notesController.text.trim(),
    );

    notifier.reset();
    setState(() {
      _saving = false;
      _saved = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final call = ref.watch(callNotifierProvider);
    final primary = widget.args.primaryColor;
    final isTrainer = widget.args.isTrainerApp;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Session complete'),
        backgroundColor: primary,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_saved) ...[
              const Icon(Icons.check_circle_rounded,
                  color: AppColors.success, size: 56),
              const SizedBox(height: 12),
              Text(
                'Session saved to your logs.',
                style: AppTextStyles.h2,
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: () => context.go(widget.args.homeRoute),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Done'),
              ),
            ] else ...[
              Text(
                'Duration: ${_formatDuration(call.durationSec)}',
                style: AppTextStyles.body,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              if (!isTrainer) ...[
                Text('Rate your session', style: AppTextStyles.h2),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (i) {
                    final star = i + 1;
                    return IconButton(
                      onPressed: () => setState(() => _rating = star),
                      icon: AnimatedScale(
                        scale: _rating == star ? 1.2 : 1,
                        duration: AppMotion.fast,
                        curve: AppMotion.curve,
                        child: Icon(
                          star <= _rating
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          color: AppColors.warning,
                          size: 36,
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 16),
              ],
              TextField(
                controller: _notesController,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: isTrainer ? 'Session notes' : 'Your notes',
                  hintText: isTrainer
                      ? 'Observations for the member…'
                      : 'How did it go?',
                ),
              ),
              const Spacer(),
              SizedBox(
                height: AppTheme.buttonHeight,
                child: ElevatedButton(
                  onPressed: _saving || (!isTrainer && _rating == 0)
                      ? null
                      : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                  ),
                  child: _saving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(isTrainer ? 'Mark as Complete' : 'Save & Exit'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatDuration(int sec) {
    final m = sec ~/ 60;
    final s = sec % 60;
    return '${m}m ${s}s';
  }
}
