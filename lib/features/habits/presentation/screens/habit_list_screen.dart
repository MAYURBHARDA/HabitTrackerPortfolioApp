import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/habit_providers.dart';

class HabitListScreen extends ConsumerWidget {
  const HabitListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitsAsync = ref.watch(habitListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Offline-First Habits')),
      body: switch (habitsAsync) {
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
        AsyncError(:final error) => Center(child: Text('Error: $error')),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}
