import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:shared/shared.dart';

import '../../core/constants.dart';
import 'schedule_provider.dart';

class ScheduleScreen extends ConsumerStatefulWidget {
  const ScheduleScreen({super.key});

  @override
  ConsumerState<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends ConsumerState<ScheduleScreen> {
  late final List<DateTime> _days;
  int _selectedDayIndex = 0;
  TimeOfDay? _selectedSlot;
  final _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final today = DateTime.now();
    _days = List.generate(
      3,
      (i) => DateTime(today.year, today.month, today.day + i),
    );
    _noteController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  List<TimeOfDay> get _slots {
    final slots = <TimeOfDay>[];
    for (var h = 6; h < 21; h++) {
      slots.add(TimeOfDay(hour: h, minute: 0));
      slots.add(TimeOfDay(hour: h, minute: 30));
    }
    return slots;
  }

  DateTime? _buildDateTime() {
    if (_selectedSlot == null) return null;
    final day = _days[_selectedDayIndex];
    return DateTime(
      day.year,
      day.month,
      day.day,
      _selectedSlot!.hour,
      _selectedSlot!.minute,
    );
  }

  Future<void> _submit() async {
    final scheduled = _buildDateTime();
    if (scheduled == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pick a date and time slot')),
      );
      return;
    }

    try {
      await ref.read(scheduleProvider.notifier).submitRequest(
            scheduledFor: scheduled,
            note: _noteController.text,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Session request submitted'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
      _noteController.clear();
      setState(() => _selectedSlot = null);
    } on ValidationException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final noteLen = _noteController.text.trim().length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Schedule'),
        actions: [
          TextButton(
            onPressed: () => context.push('/requests'),
            child: const Text('My requests'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Pick a day', style: AppTextStyles.h2),
          const SizedBox(height: 12),
          Row(
            children: List.generate(_days.length, (i) {
              final day = _days[i];
              final selected = i == _selectedDayIndex;
              final label = DateFormat('EEE d MMM').format(day);
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: i < _days.length - 1 ? 8 : 0),
                  child: ChoiceChip(
                    label: Text(label, textAlign: TextAlign.center),
                    selected: selected,
                    onSelected: (_) => setState(() => _selectedDayIndex = i),
                    selectedColor: kGuruPrimary.withValues(alpha: 0.15),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 24),
          const Text('Time slot', style: AppTextStyles.h2),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _slots.map((slot) {
              final selected = _selectedSlot == slot;
              final label = slot.format(context);
              return ChoiceChip(
                label: Text(label),
                selected: selected,
                onSelected: (_) => setState(() => _selectedSlot = slot),
                selectedColor: kGuruPrimary.withValues(alpha: 0.15),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _noteController,
            maxLength: Validators.maxNoteLength,
            maxLines: 3,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: 'Note for trainer',
              helperText: '$noteLen / ${Validators.maxNoteLength}',
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _submit,
              child: const Text('Submit request'),
            ),
          ),
        ],
      ),
    );
  }
}
