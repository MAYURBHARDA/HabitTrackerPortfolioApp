import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker_portfolio_app/core/error/app_failure.dart';

import '../providers/habit_providers.dart';

class HabitListScreen extends ConsumerWidget {
  const HabitListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Non-destructive error listener: runs once per emitted failure
    ref.listen<AppFailure?>(habitActionErrorProvider, (previous, next) {
      if (next == null) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(next.message),
            behavior: SnackBarBehavior.floating,
          ),
        );
      ref.read(habitActionErrorProvider.notifier).clear();
    });

    final habitsAsync = ref.watch(habitListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Offline-First Habits')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          _showAddHabitDialog(context);
        },
        icon: Icon(Icons.add),
        label: const Text("Add Habit"),
      ),
      body: switch (habitsAsync) {
        AsyncData(:final value) when value.isEmpty => const Center(
          child: Text('No habits yet. Tap "Add Habit" to start'),
        ),
        AsyncData(:final value) => ListView.builder(
          itemCount: value.length,
          itemBuilder: (_, index) {
            final habit = value[index];
            return CheckboxListTile(
              value: habit.completedToday,
              title: Text(habit.title),
              subtitle: Text(habit.isSynced ? 'Synced' : 'Pending sync'),
              onChanged: (_) =>
                  ref.read(habitListProvider.notifier).toggle(habit),
            );
          },
        ),
        AsyncError(:final error) => Center(
          child: Column(
            mainAxisSize: .min,
            children: [
              Text('Failed to load: $error'),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => ref.invalidate(habitListProvider),
                child: const Text("Retry"),
              ),
            ],
          ),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }

  Future<void> _showAddHabitDialog(BuildContext context) {
    return showDialog(
      context: context,
      builder: (_) => const _AddHabitDialog(),
    );
  }
}

class _AddHabitDialog extends ConsumerStatefulWidget {
  const _AddHabitDialog();

  @override
  ConsumerState<_AddHabitDialog> createState() => _AddHabitDialogState();
}

class _AddHabitDialogState extends ConsumerState<_AddHabitDialog> {
  final _controller = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _sumbit() async {
    setState(() {
      _isSubmitting = true;
    });
    final success = await ref
        .read(habitListProvider.notifier)
        .add(_controller.text);
    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
    });

    if (success) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("New Habit"),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 80,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _isSubmitting ? null : _sumbit(),
        decoration: const InputDecoration(
          hintText: "e.g., Write 1 unit test",
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
          child: const Text("Cancel"),
        ),

        FilledButton(
          onPressed: _isSubmitting ? null : _sumbit,
          child: _isSubmitting
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text("Add"),
        ),
      ],
    );
  }
}
